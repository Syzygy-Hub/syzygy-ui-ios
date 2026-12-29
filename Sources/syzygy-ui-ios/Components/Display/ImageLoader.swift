import Foundation
import SwiftUI
import SyzygyFoundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Why an image did not load. The raw value is what gets logged.
enum ImageLoadFailure: String, Error {
    case unsupportedAddress = "unsupported_address"
    /// A redirect to a refused address, or too many of them.
    case redirect
    case tooLarge = "too_large"
    case timeout
    case httpStatus = "http_status"
    case invalidImage = "invalid_image"
    case network
}

/// Fetches image bytes: `http` and `https` with a host only, redirects included (5 at most), within a
/// time and size limit.
struct ImageLoader: Sendable {
    static let maxBytes = 10 * 1024 * 1024
    static let timeout: TimeInterval = 15
    static let maxRedirects = 5
    static let shared = ImageLoader(configuration: .default)

    private let session: URLSession
    private let maxBytes: Int
    private let timeout: TimeInterval

    init(
        configuration: URLSessionConfiguration,
        maxBytes: Int = ImageLoader.maxBytes,
        timeout: TimeInterval = ImageLoader.timeout
    ) {
        self.session = URLSession(configuration: configuration)
        self.maxBytes = maxBytes
        self.timeout = timeout
    }

    static func allows(_ url: URL?) -> Bool {
        ["http", "https"].contains(url?.scheme?.lowercased() ?? "") && url?.host?.isEmpty == false
    }

    func data(from url: URL) async throws -> Data {
        guard Self.allows(url) else { throw ImageLoadFailure.unsupportedAddress }
        let task = session.dataTask(with: url)
        let download = ImageDownload(maxBytes: maxBytes)
        task.delegate = download
        // One limit for the whole load, however slowly the bytes arrive.
        let deadline = Task { [timeout] in
            try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            download.fail(.timeout)
            task.cancel()
        }
        defer { deadline.cancel() }
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                download.wait(continuation)
                task.resume()
            }
        } onCancel: {
            task.cancel()
        }
    }
}

/// Collects one response and stops it as soon as it breaks a rule.
private final class ImageDownload: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    private let maxBytes: Int
    private let lock = NSLock()
    private var buffer = Data()
    private var failure: ImageLoadFailure?
    private var redirects = 0
    private var continuation: CheckedContinuation<Data, any Error>?

    init(maxBytes: Int) {
        self.maxBytes = maxBytes
    }

    func wait(_ continuation: CheckedContinuation<Data, any Error>) {
        lock.withLock { self.continuation = continuation }
    }

    /// The first reason wins.
    func fail(_ reason: ImageLoadFailure) {
        lock.withLock { failure = failure ?? reason }
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
        let count = lock.withLock { () -> Int in
            redirects += 1
            return redirects
        }
        guard count <= ImageLoader.maxRedirects, ImageLoader.allows(request.url) else {
            fail(.redirect)
            completionHandler(nil)
            task.cancel()
            return
        }
        completionHandler(request)
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping @Sendable (URLSession.ResponseDisposition) -> Void
    ) {
        if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
            fail(.httpStatus)
            completionHandler(.cancel)
        } else if response.expectedContentLength > Int64(maxBytes) {
            fail(.tooLarge)
            completionHandler(.cancel)
        } else {
            completionHandler(.allow)
        }
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        let isTooLarge = lock.withLock { () -> Bool in
            guard buffer.count + data.count <= maxBytes else { return true }
            buffer.append(data)
            return false
        }
        if isTooLarge {
            fail(.tooLarge)
            dataTask.cancel()
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        typealias Finished = (CheckedContinuation<Data, any Error>?, Result<Data, any Error>)
        let (continuation, result) = lock.withLock { () -> Finished in
            defer { self.continuation = nil }
            let result: Result<Data, any Error>
            if let failure {
                result = .failure(failure)
            } else if let error = error as? URLError, error.code == .cancelled {
                result = .failure(CancellationError())
            } else if let error = error as? URLError, error.code == .timedOut {
                result = .failure(ImageLoadFailure.timeout)
            } else if let error = error as? URLError, error.code == .httpTooManyRedirects {
                result = .failure(ImageLoadFailure.redirect)
            } else if error != nil {
                result = .failure(ImageLoadFailure.network)
            } else {
                result = .success(buffer)
            }
            return (self.continuation, result)
        }
        continuation?.resume(with: result)
    }
}

/// Loads and decodes one image and records a failure by host and reason, never the full address.
struct ImageRequest: Sendable {
    enum Outcome {
        case loaded(Image)
        case failed
        case cancelled
    }

    var loader = ImageLoader.shared
    var logger: (any LoggerProtocol)?
    var analytics: (any AnalyticsProvider)?

    /// A blank address is a missing one: nothing is requested or recorded.
    static func isBlank(_ url: URL) -> Bool {
        let text = url.absoluteString.removingPercentEncoding ?? url.absoluteString
        return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func load(_ url: URL) async -> Outcome {
        guard !Self.isBlank(url) else { return .failed }
        do {
            let data = try await loader.data(from: url)
            guard let image = Self.image(from: data) else { throw ImageLoadFailure.invalidImage }
            return .loaded(image)
        } catch let failure as ImageLoadFailure {
            record(failure, host: url.host ?? "")
            return .failed
        } catch {
            return .cancelled
        }
    }

    private func record(_ failure: ImageLoadFailure, host: String) {
        logger?.warning("Image load failed", metadata: ["host": host, "reason": failure.rawValue])
        analytics?.track(AnalyticsEvent(
            name: "image_load_failed",
            properties: ["host": .string(host), "reason": .string(failure.rawValue)]
        ))
    }

    private static func image(from data: Data) -> Image? {
        #if canImport(UIKit)
        UIImage(data: data).map(Image.init(uiImage:))
        #else
        NSImage(data: data).map(Image.init(nsImage:))
        #endif
    }
}
