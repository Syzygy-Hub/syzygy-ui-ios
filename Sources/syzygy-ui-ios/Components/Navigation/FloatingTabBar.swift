import SwiftUI

/// A floating pill-style tab bar, showing an icon and label per item, or icons
/// only with `showsLabels: false`. Items are always read out by their label.
@MainActor
public struct FloatingTabBar<Tag: Hashable & Sendable>: View {
    @Environment(\.syzygyTheme) private var theme

    private let items: [TabBarItem<Tag>]
    @Binding private var selection: Tag
    private let showsLabels: Bool
    private let onSelectionChange: ((Tag) -> Void)?

    public init(
        items: [TabBarItem<Tag>],
        selection: Binding<Tag>,
        showsLabels: Bool = true,
        onSelectionChange: ((Tag) -> Void)? = nil
    ) {
        self.items = items
        self._selection = selection
        self.showsLabels = showsLabels
        self.onSelectionChange = onSelectionChange
    }

    func select(_ tag: Tag) {
        selection = tag
        onSelectionChange?(tag)
    }

    public var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(items) { item in
                Button {
                    select(item.tag)
                } label: {
                    VStack(spacing: theme.spacing.xxs) {
                        Image(systemName: item.systemImage)
                            .font(theme.typography.body)
                            .accessibilityHidden(true)
                        if showsLabels {
                            Text(item.label)
                                .font(theme.typography.caption)
                        }
                    }
                    .foregroundStyle(selection == item.tag ? theme.colors.onPrimary : theme.colors.textSecondary)
                    .padding(.horizontal, showsLabels ? theme.spacing.sm : 0)
                    .frame(minWidth: showsLabels ? 64 : 44, minHeight: showsLabels ? 48 : 44)
                    .background(selection == item.tag ? theme.colors.primary : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: showsLabels ? theme.radius.md : theme.radius.full))
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(item.label)
                .accessibilityAddTraits(selection == item.tag ? [.isSelected] : [])
            }
        }
        .padding(theme.spacing.xs)
        .background(theme.colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: showsLabels ? theme.radius.lg : theme.radius.full))
        .themedElevation(theme.elevation.md)
    }
}
