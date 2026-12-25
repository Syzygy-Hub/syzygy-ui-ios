import SwiftUI

/// A small numeric/dot badge meant to overlay an icon (e.g. a bell with an
/// unread count). Distinct from `Badge`, which is a standalone labeled pill.
@MainActor
public struct CountBadge: View {
    @Environment(\.syzygyTheme) private var theme

    private let count: Int?
    private let maxDisplayCount: Int

    public init(count: Int? = nil, maxDisplayCount: Int = 99) {
        self.count = count
        self.maxDisplayCount = maxDisplayCount
    }

    public var body: some View {
        Group {
            if let count, count >= 1 {
                Text(displayText(for: count))
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.onDestructive)
                    .padding(.horizontal, count > 9 ? theme.spacing.xs : 0)
                    .frame(minWidth: 16, minHeight: 16)
                    .background(theme.colors.destructive)
                    .clipShape(Capsule())
            } else {
                Circle()
                    .fill(theme.colors.destructive)
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(count.map {
            theme.strings.format(theme.strings.unread, ["count": $0])
        } ?? theme.strings.new)
    }

    private func displayText(for count: Int) -> String {
        count > maxDisplayCount ? "\(maxDisplayCount)+" : "\(count)"
    }
}
