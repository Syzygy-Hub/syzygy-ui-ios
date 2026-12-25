import SwiftUI

/// A section title with an optional trailing text action (e.g. "See All").
@MainActor
public struct SectionHeader: View {
    @Environment(\.syzygyTheme) private var theme

    private let title: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(_ title: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        HStack {
            Text(title)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.colors.primary)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
        }
        .padding(.horizontal, theme.spacing.md)
        .frame(minHeight: 32)
    }
}
