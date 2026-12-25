import SwiftUI

/// A MultiSelect-style text input: type and submit to add a tag, rendered
/// as a `Chip` you can dismiss to remove it.
@MainActor
public struct TagInput: View {
    @Environment(\.syzygyTheme) private var theme

    @Binding private var tags: [String]
    private let placeholder: String?
    private let onAdd: ((String) -> Void)?
    private let onRemove: ((String) -> Void)?

    @State private var draft: String = ""

    public init(
        tags: Binding<[String]>,
        placeholder: String? = nil,
        onAdd: ((String) -> Void)? = nil,
        onRemove: ((String) -> Void)? = nil
    ) {
        self._tags = tags
        self.placeholder = placeholder
        self.onAdd = onAdd
        self.onRemove = onRemove
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            if !tags.isEmpty {
                FlowLayout(spacing: theme.spacing.xs) {
                    ForEach(tags, id: \.self) { tag in
                        Chip(tag, onRemove: { remove(tag) })
                    }
                }
            }

            TextField(
                placeholder ?? theme.strings.addTag,
                text: $draft,
                prompt: themedPrompt(placeholder ?? theme.strings.addTag, theme)
            )
            .font(theme.typography.body)
            .foregroundStyle(theme.colors.textPrimary)
            .tint(theme.colors.primary)
            .padding(.horizontal, theme.spacing.sm)
            .fieldChrome()
            .onSubmit(commitDraft)
        }
    }

    static func tagToAdd(_ draft: String, to tags: [String]) -> String? {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || tags.contains(trimmed) ? nil : trimmed
    }

    private func commitDraft() {
        guard let tag = Self.tagToAdd(draft, to: tags) else { return }
        tags.append(tag)
        onAdd?(tag)
        draft = ""
    }

    private func remove(_ tag: String) {
        tags.removeAll { $0 == tag }
        onRemove?(tag)
    }
}
