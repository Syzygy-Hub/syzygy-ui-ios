import SwiftUI
import SyzygyFoundation

/// A filled, high-emphasis call-to-action button. While `isLoading` is true it
/// shows a spinner and ignores taps.
@MainActor
public struct PrimaryButton: View {
    @Environment(\.syzygyTheme) private var theme

    private let title: String
    private let isLoading: Bool
    private let action: () -> Void
    private var tracking = ButtonTracking.silent

    public init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        _ title: String,
        isLoading: Bool = false,
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isLoading = isLoading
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
            ZStack {
                Text(title)
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(theme.colors.textSecondary)
                        .accessibilityHidden(true)
                }
            }
            .modifier(ButtonSurface(foreground: \.onPrimary, fill: \.primary, outline: nil))
        }
        .buttonStyle(SurfaceButtonStyle())
        .disabled(isLoading)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? theme.strings.loading : "")
    }
}
