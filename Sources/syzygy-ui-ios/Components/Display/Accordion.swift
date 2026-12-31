import SwiftUI

/// A group of expandable sections. By default opening one closes the others;
/// pass `allowsMultipleOpen: true` to let them stay open. One section makes a
/// collapsible view.
@MainActor
public struct AccordionSection: Identifiable {
    public let id: String
    public let title: String
    public let content: AnyView

    public init<Content: View>(id: String, title: String, @ViewBuilder content: () -> Content) {
        self.id = id
        self.title = title
        self.content = AnyView(content())
    }
}

@MainActor
public struct Accordion: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let sections: [AccordionSection]
    private let allowsMultipleOpen: Bool

    @State private var expandedIDs: Set<String>

    public init(
        sections: [AccordionSection],
        allowsMultipleOpen: Bool = false,
        initiallyExpanded: Set<String> = []
    ) {
        self.sections = sections
        self.allowsMultipleOpen = allowsMultipleOpen
        self._expandedIDs = State(initialValue: initiallyExpanded)
    }

    public var body: some View {
        VStack(spacing: theme.spacing.sm) {
            ForEach(sections) { section in
                sectionView(section)
            }
        }
    }

    private func sectionView(_ section: AccordionSection) -> some View {
        let isExpanded = expandedIDs.contains(section.id)

        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : theme.animation.standard()) {
                    expandedIDs = Self.toggled(expandedIDs, section.id, allowsMultipleOpen: allowsMultipleOpen)
                }
            } label: {
                HStack {
                    Text(section.title)
                        .font(theme.typography.headline)
                        .foregroundStyle(theme.colors.textPrimary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .foregroundStyle(theme.colors.textSecondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, theme.spacing.md)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(section.title)
            .accessibilityValue(isExpanded ? theme.strings.expanded : theme.strings.collapsed)

            if isExpanded {
                section.content
                    .padding(.horizontal, theme.spacing.md)
                    .padding(.bottom, theme.spacing.md)
                    .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(theme.colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.md))
    }

    static func toggled(_ expanded: Set<String>, _ id: String, allowsMultipleOpen: Bool) -> Set<String> {
        if expanded.contains(id) { return expanded.subtracting([id]) }
        return allowsMultipleOpen ? expanded.union([id]) : [id]
    }
}
