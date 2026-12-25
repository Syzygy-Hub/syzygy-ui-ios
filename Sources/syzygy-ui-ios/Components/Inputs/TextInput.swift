import SwiftUI

/// A labeled text field with an optional error state.
@MainActor
public struct TextInput: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    @Binding private var text: String
    private let placeholder: String
    private let errorMessage: String?
    private let maxLength: Int?

    public init(
        label: String,
        text: Binding<String>,
        placeholder: String = "",
        errorMessage: String? = nil,
        maxLength: Int? = nil
    ) {
        self.label = label
        self._text = text
        self.placeholder = placeholder
        self.errorMessage = errorMessage
        self.maxLength = maxLength
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            TextField(label, text: $text, prompt: themedPrompt(placeholder, theme))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textPrimary)
                .tint(theme.colors.primary)
                .padding(.horizontal, theme.spacing.sm)
                .fieldChrome(hasError: errorMessage != nil)
                .accessibilityLabel(label)
                .accessibilityHint(errorMessage.map { "\(theme.strings.error): \($0)" } ?? "")

            if let errorMessage {
                Text(errorMessage)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.error)
            }

            if let maxLength {
                Text("\(text.count)/\(maxLength)")
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}
