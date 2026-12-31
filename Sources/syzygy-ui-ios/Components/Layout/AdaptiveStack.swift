import SwiftUI

/// A stack that lays out children horizontally when available width is at
/// or above `breakpoint`, and vertically below it. It fills the width and is as tall as its content.
@MainActor
public struct AdaptiveStack<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let breakpoint: CGFloat
    private let spacing: CGFloat?
    private let content: Content

    public init(breakpoint: CGFloat = 500, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.breakpoint = breakpoint
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        let spacing = spacing ?? theme.spacing.md
        // The row says it needs `breakpoint`, so it is chosen exactly when that much width is there.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) { content }
                .frame(minWidth: 0, idealWidth: breakpoint, maxWidth: .infinity)
            VStack(spacing: spacing) { content }
                .frame(maxWidth: .infinity)
        }
    }
}
