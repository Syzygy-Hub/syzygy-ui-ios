import SwiftUI
import SyzygyFoundation

/// A consistent back navigation button.
@MainActor
public struct BackButton: View {
    @Environment(\.syzygyTheme) private var theme

    private let action: () -> Void
    private var tracking = ButtonTracking.silent

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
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
            HStack(spacing: theme.spacing.xs) {
                Image(systemName: "chevron.left")
                    .accessibilityHidden(true)
                Text(theme.strings.back)
            }
            .font(theme.typography.body)
            .foregroundStyle(theme.colors.primary)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(theme.strings.back)
    }
}
