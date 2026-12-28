import SwiftUI
import SyzygyFoundation

/// A compact, icon-only button with a guaranteed 44pt touch target.
@MainActor
public struct IconButton: View {
    @Environment(\.syzygyTheme) private var theme

    private let systemImage: String
    private let accessibilityLabel: String
    private let action: () -> Void
    private var tracking = ButtonTracking.silent

    public init(systemImage: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        systemImage: String,
        accessibilityLabel: String,
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
        self.tracking = ButtonTracking(name: trackingName, logger: logger, analytics: analytics)
    }

    /// What a tap runs.
    func tap() {
        tracking.record()
        action()
    }

    public var body: some View {
        Button(action: tap) {
            Image(systemName: systemImage)
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.primary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(accessibilityLabel)
    }
}
