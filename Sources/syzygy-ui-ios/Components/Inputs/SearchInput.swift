import SwiftUI

/// A search field with a leading icon, trailing clear button, and built-in debounce.
@MainActor
public struct SearchInput: View {
    @Environment(\.syzygyTheme) private var theme

    @Binding private var text: String
    private let placeholder: String?
    private let debounceInterval: Duration
    private let onSearchTextChanged: ((String) -> Void)?

    @State private var debouncer: SearchDebouncer

    public init(
        text: Binding<String>,
        placeholder: String? = nil,
        debounceInterval: Duration = .milliseconds(300),
        onSearchTextChanged: ((String) -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.debounceInterval = debounceInterval
        self.onSearchTextChanged = onSearchTextChanged
        self._debouncer = State(initialValue: SearchDebouncer(initialText: text.wrappedValue))
    }

    private var interval: TimeInterval {
        let parts = debounceInterval.components
        return TimeInterval(parts.seconds) + TimeInterval(parts.attoseconds) / 1e18
    }

    public var body: some View {
        let title = placeholder ?? theme.strings.search
        HStack(spacing: theme.spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            TextField(title, text: $text, prompt: themedPrompt(title, theme))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textPrimary)
                .tint(theme.colors.primary)
                .frame(minHeight: 44)
                .accessibilityLabel(title)
                .accessibilityAddTraits(.isSearchField)

            if !text.isEmpty {
                Button {
                    text = ""
                    if let onSearchTextChanged { debouncer.sendNow("", send: onSearchTextChanged) }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(theme.colors.textSecondary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(theme.strings.clearSearch)
            }
        }
        .padding(.leading, theme.spacing.sm)
        .fieldChrome()
        .onChange(of: text) { _, newValue in
            guard let onSearchTextChanged else { return }
            debouncer.textChanged(newValue, after: interval, send: onSearchTextChanged)
        }
        .onDisappear { debouncer.cancel() }
    }
}
