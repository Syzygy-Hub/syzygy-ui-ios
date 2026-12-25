import SwiftUI

/// A bottom-anchored sheet surface with a grab handle and top-rounded corners,
/// for placing in your own layout. `.bottomSheet(isPresented:)` uses the
/// system sheet instead.
@MainActor
public struct BottomSheet<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(theme.colors.border)
                .frame(width: 36, height: 4)
                .padding(.top, theme.spacing.sm)
                .padding(.bottom, theme.spacing.md)
                .accessibilityHidden(true)

            content
        }
        .frame(maxWidth: .infinity)
        .background(theme.colors.surface)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: theme.radius.lg,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: theme.radius.lg
            )
        )
        .themedElevation(theme.elevation.lg)
    }
}

/// The content of the system sheet, sized to fit and scrolling when too tall.
@MainActor
private struct SheetBody<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme
    let content: () -> Content
    @State private var height: CGFloat = 0

    var body: some View {
        ScrollView {
            content()
                .padding(.top, theme.spacing.lg)
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(height > 0 ? [.height(height)] : [.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(theme.colors.surface)
        .presentationCornerRadius(theme.radius.lg)
    }
}

public extension View {
    /// Presents the system sheet, fitted to its content, when `isPresented` is true.
    @MainActor
    func bottomSheet<SheetContent: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> SheetContent
    ) -> some View {
        sheet(isPresented: isPresented) {
            SheetBody(content: content)
        }
    }
}
