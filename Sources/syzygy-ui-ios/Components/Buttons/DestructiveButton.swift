import SwiftUI
import SyzygyFoundation

/// A filled button for irreversible or destructive actions.
@MainActor
public struct DestructiveButton: View {
    private let title: String
    private let action: () -> Void
    private var tracking = ButtonTracking.silent

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    /// A button that also records its taps: info "Button tapped" to `logger` and `button_tap`
    /// to `analytics`, both with `button` set to `trackingName`. With a `nil` name nothing is recorded.
    public init(
        _ title: String,
        trackingName: String?,
        logger: (any LoggerProtocol)? = nil,
        analytics: (any AnalyticsProvider)? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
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
            Text(title)
                .modifier(ButtonSurface(foreground: \.onDestructive, fill: \.destructive, outline: nil))
        }
        .buttonStyle(SurfaceButtonStyle())
        .accessibilityLabel(title)
    }
}
