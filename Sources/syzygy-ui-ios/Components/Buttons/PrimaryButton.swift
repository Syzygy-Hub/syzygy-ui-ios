import SwiftUI

/// A filled, high-emphasis call-to-action button. While `isLoading` is true it
/// shows a spinner and ignores taps.
@MainActor
public struct PrimaryButton: View {
    @Environment(\.syzygyTheme) private var theme

    private let title: String
    private let isLoading: Bool
    private let action: () -> Void

    public init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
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
