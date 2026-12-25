import SwiftUI

/// A password field with a show/hide toggle.
@MainActor
public struct SecureInput: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    @Binding private var text: String
    private let placeholder: String
    @State private var isRevealed = false

    public init(label: String, text: Binding<String>, placeholder: String = "") {
        self.label = label
        self._text = text
        self.placeholder = placeholder
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            HStack(spacing: theme.spacing.sm) {
                Group {
                    if isRevealed {
                        TextField(label, text: $text, prompt: themedPrompt(placeholder, theme))
                    } else {
                        SecureField(label, text: $text, prompt: themedPrompt(placeholder, theme))
                    }
                }
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textPrimary)
                .tint(theme.colors.primary)
                .frame(minHeight: 44)
                .accessibilityLabel(label)

                Button {
                    isRevealed.toggle()
                } label: {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                        .foregroundStyle(theme.colors.textSecondary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(isRevealed ? theme.strings.hidePassword : theme.strings.showPassword)
            }
            .padding(.leading, theme.spacing.sm)
            .fieldChrome()
        }
    }
}
