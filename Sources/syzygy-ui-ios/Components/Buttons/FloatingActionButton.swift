import SwiftUI
import SyzygyFoundation

/// A circular, elevated primary action button, typically anchored to a
/// corner of the screen.
@MainActor
public struct FloatingActionButton: View {
    @Environment(\.syzygyTheme) private var theme

    private let icon: Image
    private let accessibilityLabel: String
    private let action: () -> Void
    private var tracking = ButtonTracking.silent

    public init(icon: Image, accessibilityLabel: String, action: @escaping () -> Void) {
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public init(systemName: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.init(icon: Image(systemName: systemName), accessibilityLabel: accessibilityLabel, action: action)
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        icon: Image,
        accessibilityLabel: String,
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.action = action
        self.tracking = ButtonTracking(name: trackingName, logger: logger, analytics: analytics)
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        systemName: String,
        accessibilityLabel: String,
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            icon: Image(systemName: systemName),
            accessibilityLabel: accessibilityLabel,
            trackingName: trackingName,
            logger: logger,
            analytics: analytics,
            action: action
        )
    }

    /// What a tap runs.
    func tap() {
        tracking.record()
        action()
    }

    public var body: some View {
        Button(action: tap) {
            icon
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.onPrimary)
                .frame(width: 56, height: 56)
                .background(Circle().fill(theme.colors.primary))
        }
        .buttonStyle(.plain)
        .themedElevation(theme.elevation.lg)
        .accessibilityLabel(accessibilityLabel)
    }
}
