import SwiftUI

/// A labeled picker over a fixed list of options. By default it opens the
/// system menu; with `searchable: true` it expands into a list with a search
/// field, because a `Menu` cannot hold one.
@MainActor
public struct Dropdown<Option: Hashable>: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let label: String
    @Binding private var selection: Option
    private let options: [Option]
    private let searchable: Bool
    private let optionTitle: (Option) -> String

    @State private var isExpanded = false
    @State private var query = ""

    public init(
        label: String,
        selection: Binding<Option>,
        options: [Option],
        searchable: Bool = false,
        optionTitle: @escaping (Option) -> String
    ) {
        self.label = label
        self._selection = selection
        self.options = options
        self.searchable = searchable
        self.optionTitle = optionTitle
    }

    private var motion: Animation? {
        reduceMotion ? nil : theme.animation.standard(theme.animation.duration.fast)
    }

    private var filteredOptions: [Option] {
        Self.filter(options, query: query, title: optionTitle)
    }

    static func filter(_ options: [Option], query: String, title: (Option) -> String) -> [Option] {
        guard !query.isEmpty else { return options }
        return options.filter { title($0).localizedCaseInsensitiveContains(query) }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            if searchable {
                searchableList
            } else {
                menu
            }
        }
    }

    private var trigger: some View {
        HStack {
            Text(optionTitle(selection))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textPrimary)

            Spacer()

            Image(systemName: "chevron.up.chevron.down")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, theme.spacing.sm)
        .fieldChrome()
    }

    private var menu: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    if option == selection {
                        Label(optionTitle(option), systemImage: "checkmark")
                    } else {
                        Text(optionTitle(option))
                    }
                }
            }
        } label: {
            trigger
        }
        .accessibilityLabel(label)
        .accessibilityValue(optionTitle(selection))
    }

    @ViewBuilder
    private var searchableList: some View {
        Button {
            withAnimation(motion) { isExpanded.toggle() }
        } label: {
            trigger
        }
        .accessibilityLabel(label)
        .accessibilityValue(
            "\(optionTitle(selection)), \(isExpanded ? theme.strings.expanded : theme.strings.collapsed)"
        )

        if isExpanded {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                TextField(theme.strings.search, text: $query, prompt: themedPrompt(theme.strings.search, theme))
                    .foregroundStyle(theme.colors.textPrimary)
                    .padding(.horizontal, theme.spacing.sm)
                    .frame(minHeight: 44)
                    .background(theme.colors.surfaceSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(filteredOptions, id: \.self) { option in
                            Button {
                                selection = option
                                query = ""
                                withAnimation(motion) {
                                    isExpanded = false
                                }
                            } label: {
                                HStack {
                                    Text(optionTitle(option))
                                        .foregroundStyle(theme.colors.textPrimary)
                                    Spacer()
                                    if option == selection {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(theme.colors.primary)
                                            .accessibilityHidden(true)
                                    }
                                }
                                .padding(.horizontal, theme.spacing.sm)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .accessibilityAddTraits(option == selection ? [.isSelected] : [])
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
            .padding(theme.spacing.xs)
            .background(theme.colors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: theme.radius.sm)
                    .stroke(theme.colors.border, lineWidth: UIBorderWidth.thin)
            )
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
            .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .top)))
        }
    }
}
