import Foundation

/// Waits for typing to pause, sends only the latest text and never the same text twice.
@available(iOS 17, macOS 10.15, *)
@MainActor
final class SearchDebouncer {
    private(set) var lastSent: String
    private var pending: Task<Void, Never>?

    init(initialText: String = "") {
        lastSent = initialText
    }

    func textChanged(_ text: String, after interval: TimeInterval, send: @escaping (String) -> Void) {
        pending?.cancel()
        guard text != lastSent else { return }
        pending = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(max(interval, 0) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.sendNow(text, send: send)
        }
    }

    func sendNow(_ text: String, send: (String) -> Void) {
        pending?.cancel()
        guard text != lastSent else { return }
        lastSent = text
        send(text)
    }

    func cancel() {
        pending?.cancel()
    }
}
