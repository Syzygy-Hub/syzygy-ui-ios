import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import SyzygyFoundation
import SyzygyFoundationTesting
import Testing
@testable import syzygy_ui_ios

/// A scripted server. Replies are chosen by the last part of the path.
private final class FakeImageServer: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var requested: [String] = []
    static let lock = NSLock()

    static let png: Data = {
        let context = CGContext(
            data: nil, width: 2, height: 2, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        let data = NSMutableData()
        if let image = context?.makeImage(),
           let target = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil) {
            CGImageDestinationAddImage(target, image, nil)
            CGImageDestinationFinalize(target)
        }
        return data as Data
    }()

    static func count(of url: String) -> Int {
        lock.withLock { requested.filter { $0 == url }.count }
    }

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        guard let url = request.url else { return }
        Self.lock.withLock { Self.requested.append(url.absoluteString) }
        switch url.lastPathComponent {
        case "ok.png": send(Self.png)
        case "missing.png": send(Self.png, status: 404)
        case "text.png": send(Data("not a picture".utf8))
        case "declared-large.png": send(Data(count: 10), headers: ["Content-Length": "5000"])
        case "streamed-large.png":
            respond(url: url, status: 200, headers: [:])
            for _ in 0..<5 { client?.urlProtocol(self, didLoad: Data(count: 400)) }
            client?.urlProtocolDidFinishLoading(self)
        case "exact.bin": send(Data(count: 1000))
        case "slow.png": respond(url: url, status: 200, headers: [:])
        case "offline.png": client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
        case "to-file.png": redirect(to: "file:///etc/hosts")
        case "to-ftp.png": redirect(to: "ftp://files.example.test/a.png")
        case "to-ok.png": redirect(to: "https://images.example.test/ok.png")
        case "loop.png": redirect(to: "https://images.example.test/loop.png")
        case "to-nohost.png": redirect(to: "https:///nohost.png")
        case let name where name.hasPrefix("hop-"):
            let left = Int(name.dropFirst(4).dropLast(4)) ?? 0
            redirect(to: "https://images.example.test/\(left > 1 ? "hop-\(left - 1).png" : "ok.png")")
        default: client?.urlProtocol(self, didFailWithError: URLError(.badURL))
        }
    }

    private func respond(url: URL, status: Int, headers: [String: String]) {
        guard let response = HTTPURLResponse(
            url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers
        ) else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    }

    private func send(_ data: Data, status: Int = 200, headers: [String: String] = [:]) {
        guard let url = request.url else { return }
        respond(url: url, status: status, headers: headers)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    private func redirect(to target: String) {
        guard let url = request.url, let next = URL(string: target),
              let response = HTTPURLResponse(
                  url: url, statusCode: 302, httpVersion: "HTTP/1.1", headerFields: ["Location": target]
              ) else { return }
        client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: next), redirectResponse: response)
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocolDidFinishLoading(self)
    }
}

@Suite("Image loading")
struct ImageLoadingTests {
    private func loader(maxBytes: Int = 1000, timeout: TimeInterval = 20) -> ImageLoader {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [FakeImageServer.self]
        return ImageLoader(configuration: configuration, maxBytes: maxBytes, timeout: timeout)
    }

    private func url(_ name: String) throws -> URL {
        try #require(URL(string: "https://images.example.test/\(name)?token=secret"))
    }

    private func failure(_ address: String, loader: ImageLoader? = nil) async throws -> ImageLoadFailure? {
        let target = try #require(URL(string: address))
        do {
            _ = try await (loader ?? self.loader()).data(from: target)
            return nil
        } catch {
            return try #require(error as? ImageLoadFailure)
        }
    }

    private func failure(named name: String) async throws -> ImageLoadFailure? {
        try await failure("https://images.example.test/\(name)")
    }

    @Test func limitsAreTheSpecifiedOnes() {
        #expect(ImageLoader.maxBytes == 10 * 1024 * 1024)
        #expect(ImageLoader.timeout == 15)
    }

    @Test func loadsOverHttpAndHttps() async throws {
        for scheme in ["http", "https", "HTTPS"] {
            let target = try #require(URL(string: "\(scheme)://images.example.test/ok.png"))
            #expect(try await loader().data(from: target) == FakeImageServer.png)
        }
    }

    @Test(arguments: [
        "file:///etc/hosts", "data:image/png;base64,AAAA", "ftp://images.example.test/a.png", "images/a.png",
        "https:///nohost.png", "http:nohost"
    ])
    func otherAddressesAreRefused(address: String) async throws {
        #expect(try await failure(address) == .unsupportedAddress)
        #expect(FakeImageServer.count(of: address) == 0)
    }

    @Test func redirectsAreCheckedToo() async throws {
        #expect(try await failure(named: "to-file.png") == .redirect)
        #expect(try await failure(named: "to-ftp.png") == .redirect)
        #expect(try await failure(named: "loop.png") == .redirect)
        #expect(try await loader().data(from: url("to-ok.png")) == FakeImageServer.png)
    }

    @Test func fiveRedirectsAreFollowedAndNoMore() async throws {
        #expect(try await loader().data(from: url("hop-5.png")) == FakeImageServer.png)
        #expect(try await failure(named: "hop-6.png") == .redirect)
        #expect(try await failure(named: "to-nohost.png") == .redirect)
    }

    @Test func anIPv6HostIsLoggedWithoutBrackets() async throws {
        let logger = MockLogger()
        let target = try #require(URL(string: "http://[::1]/missing.png"))
        _ = await ImageRequest(loader: loader(), logger: logger).load(target)
        #expect(logger.entries.first?.metadata["host"] == "::1")
    }

    @Test func sizeIsCheckedDeclaredAndWhileReading() async throws {
        #expect(try await failure(named: "declared-large.png") == .tooLarge)
        #expect(try await failure(named: "streamed-large.png") == .tooLarge)
        #expect(try await loader().data(from: url("exact.bin")).count == 1000)
    }

    @Test func otherFailures() async throws {
        #expect(try await failure(named: "missing.png") == .httpStatus)
        #expect(try await failure(named: "offline.png") == .network)
        #expect(
            try await failure("https://images.example.test/slow.png", loader: loader(timeout: 0.3)) == .timeout
        )
    }

    @Test func aFailureIsRecordedByHostAndReasonOnly() async throws {
        let logger = MockLogger()
        let analytics = SpyAnalyticsProvider()
        let request = ImageRequest(loader: loader(), logger: logger, analytics: analytics)
        guard case .failed = await request.load(try url("text.png")) else {
            Issue.record("expected a failure")
            return
        }
        let expected = ["host": "images.example.test", "reason": "invalid_image"]
        #expect(logger.entries.map(\.level) == [.warning])
        #expect(logger.entries.first?.metadata == expected)
        #expect(logger.entries.first?.message == "Image load failed")
        #expect(analytics.trackedEvents.map(\.name) == ["image_load_failed"])
        #expect(analytics.trackedEvents.first?.properties == [
            "host": "images.example.test", "reason": "invalid_image"
        ])
    }

    @Test func reasonsHaveTheSharedNames() {
        let all: [ImageLoadFailure] = [
            .unsupportedAddress, .redirect, .tooLarge, .timeout, .httpStatus, .invalidImage, .network
        ]
        #expect(all.map(\.rawValue) == [
            "unsupported_address", "redirect", "too_large", "timeout", "http_status", "invalid_image", "network"
        ])
    }

    @Test func aBlankAddressIsNotReported() async throws {
        let logger = MockLogger()
        let analytics = SpyAnalyticsProvider()
        let blank = try #require(URL(string: "%20%20"))
        guard case .failed = await ImageRequest(loader: loader(), logger: logger, analytics: analytics)
            .load(blank) else {
            Issue.record("expected the fallback")
            return
        }
        #expect(logger.entries.isEmpty)
        #expect(analytics.trackedEvents.isEmpty)
    }

    @Test func successAndCancellationRecordNothing() async throws {
        let logger = MockLogger()
        let request = ImageRequest(loader: loader(), logger: logger)
        guard case .loaded = await request.load(try url("ok.png")) else {
            Issue.record("expected an image")
            return
        }
        let slow = try url("slow.png")
        let task = Task { await request.load(slow) }
        try await Task.sleep(nanoseconds: 200_000_000)
        task.cancel()
        guard case .cancelled = await task.value else {
            Issue.record("expected cancellation")
            return
        }
        #expect(logger.entries.isEmpty)
    }
}
