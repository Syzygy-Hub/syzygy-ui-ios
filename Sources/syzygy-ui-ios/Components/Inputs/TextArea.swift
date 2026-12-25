import SwiftUI

/// A labeled multi-line text input, sized to a fixed number of visible lines.
@MainActor
public struct TextArea: View {
    @Environment(\.syzygyTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var lineHeight: CGFloat = 22

    private let label: String
    @Binding private var text: String
    private let placeholder: String
    private let minLines: Int
    private let maxLines: Int

    public init(
        label: String,
        text: Binding<String>,
        placeholder: String = "",
        minLines: Int = 3,
        maxLines: Int = 6
    ) {
        self.label = label
        self._text = text
        self.placeholder = placeholder
        self.minLines = minLines
        self.maxLines = maxLines
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textTertiary)
                        .padding(.horizontal, theme.spacing.xs)
                        .padding(.vertical, theme.spacing.sm)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $text)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textPrimary)
                    .tint(theme.colors.primary)
                    .scrollContentBackground(.hidden)
                    .accessibilityLabel(label)
                    .accessibilityHint(placeholder)
            }
            .padding(.horizontal, theme.spacing.xs)
            .frame(
                minHeight: lineHeight * CGFloat(minLines) + theme.spacing.md,
                maxHeight: lineHeight * CGFloat(max(maxLines, minLines)) + theme.spacing.md
            )
            .fieldChrome()
        }
    }
}
