import SwiftUI

/// A centered dialog card over a dimmed scrim. Tapping the scrim invokes
/// `onDismissBackground`, if provided. Content taller than the screen scrolls.
@MainActor
public struct ModalDialog<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let content: Content
    private let onDismissBackground: (() -> Void)?

    public init(onDismissBackground: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.onDismissBackground = onDismissBackground
        self.content = content()
    }

    public var body: some View {
        ZStack {
            theme.colors.scrim.opacity(theme.colors.overlayAlpha)
                .ignoresSafeArea()
                .onTapGesture { onDismissBackground?() }
                .accessibilityHidden(true)

            ViewThatFits(in: .vertical) {
                card
                ScrollView { card }
            }
            .padding(theme.spacing.xl)
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { onDismissBackground?() }
    }

    private var card: some View {
        content
            .padding(theme.spacing.lg)
            .background(theme.colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.lg))
            .compositingGroup()
            .themedElevation(theme.elevation.lg)
    }
}

/// Presents a `ModalDialog` over the whole screen when `isPresented` is true.
public extension View {
    @MainActor
    func modal<ModalContent: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> ModalContent
    ) -> some View {
        modifier(OverlayPresenter(isPresented: isPresented) { isVisible in
            if isVisible {
                ModalDialog(
                    onDismissBackground: { isPresented.wrappedValue = false },
                    content: content
                )
                .transition(.opacity)
            }
        })
    }
}
