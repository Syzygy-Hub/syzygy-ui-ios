import SwiftUI

/// A compact tag/chip with an optional trailing remove button.
@MainActor
public struct Chip: View {
    @Environment(\.syzygyTheme) private var theme

    private let text: String
    private let onRemove: (() -> Void)?

    public init(_ text: String, onRemove: (() -> Void)? = nil) {
        self.text = text
        self.onRemove = onRemove
    }

    public var body: some View {
        HStack(spacing: theme.spacing.xs) {
            Text(text)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textPrimary)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.colors.textSecondary)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(theme.strings.format(theme.strings.remove, ["name": text]))
            }
        }
        .padding(.leading, theme.spacing.sm)
        .padding(.trailing, onRemove == nil ? theme.spacing.sm : 0)
        .padding(.vertical, onRemove == nil ? theme.spacing.xs : 0)
        .background(theme.colors.surface)
        .overlay(
            Capsule()
                .stroke(theme.colors.border, lineWidth: UIBorderWidth.regular)
        )
        .clipShape(Capsule())
        .accessibilityElement(children: .contain)
    }
}
