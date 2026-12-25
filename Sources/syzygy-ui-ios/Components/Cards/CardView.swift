import SwiftUI

/// A generic card container with a token-driven shadow and corner radius.
@MainActor
public struct CardView<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(theme.spacing.md)
            .background(theme.colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.lg))
            .shadow(color: theme.colors.overlay.opacity(0.08), radius: theme.elevation.md, x: 0, y: 2)
    }
}
