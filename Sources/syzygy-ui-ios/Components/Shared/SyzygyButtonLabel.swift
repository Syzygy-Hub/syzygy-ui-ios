import SwiftUI

/// The shared look of the full-width buttons, including the disabled state.
struct ButtonSurface: ViewModifier {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    let foreground: KeyPath<SyzygyColors, Color>
    let fill: KeyPath<SyzygyColors, Color>?
    let outline: KeyPath<SyzygyColors, Color>?

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.radius.md)
        let background: Color = if let fill {
            theme.colors[keyPath: isEnabled ? fill : \SyzygyColors.disabled]
        } else {
            Color.clear
        }
        content
            .font(theme.typography.headline)
            .foregroundStyle(theme.colors[keyPath: isEnabled ? foreground : \SyzygyColors.textSecondary])
            .multilineTextAlignment(.center)
            .padding(.horizontal, theme.spacing.md)
            .padding(.vertical, theme.spacing.xs)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(background)
            .overlay {
                if let outline {
                    shape.stroke(
                        theme.colors[keyPath: isEnabled ? outline : \SyzygyColors.border],
                        lineWidth: UIBorderWidth.regular
                    )
                }
            }
            .clipShape(shape)
            .contentShape(shape)
    }
}

/// Dims only while pressed. The system styles also dim disabled buttons, which
/// would make the disabled colours above unreadable.
struct SurfaceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? UIOpacity.secondary : 1)
    }
}
