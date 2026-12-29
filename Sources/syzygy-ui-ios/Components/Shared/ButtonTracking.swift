import Foundation
import SyzygyFoundation

/// What a button records when a tap runs its action. Without a name, or with a blank one, nothing is recorded:
/// a button's title is never used.
struct ButtonTracking: Sendable {
    var name: String?
    var logger: (any LoggerProtocol)?
    var analytics: (any AnalyticsProvider)?

    static let silent = ButtonTracking()

    func record() {
        guard let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        logger?.info("Button tapped", metadata: ["button": name])
        analytics?.track(AnalyticsEvent(name: "button_tap", properties: ["button": .string(name)]))
    }
}
