import SwiftUI

/// The surface, border and radius shared by the input fields.
struct FieldChrome: ViewModifier {
    @Environment(\.syzygyTheme) private var theme
    var hasError = false

    func body(content: Content) -> some View {
        content
            .frame(minHeight: 44)
            .background(theme.colors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: theme.radius.sm)
                    .stroke(hasError ? theme.colors.destructive : theme.colors.border, lineWidth: UIBorderWidth.regular)
            )
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
    }
}

extension View {
    func fieldChrome(hasError: Bool = false) -> some View {
        modifier(FieldChrome(hasError: hasError))
    }
}

/// Placeholder text in the theme's colour.
@MainActor
func themedPrompt(_ text: String, _ theme: SyzygyTheme) -> Text {
    Text(text).foregroundStyle(theme.colors.textTertiary)
}
