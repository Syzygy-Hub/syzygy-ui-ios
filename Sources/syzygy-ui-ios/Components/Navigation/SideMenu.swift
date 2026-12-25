import SwiftUI

/// A slide-in side navigation panel (also known as a "Drawer"), presented
/// via an `isOpen` binding, sliding in from the leading edge over a dimming
/// scrim.
@MainActor
public struct SideMenu<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding private var isOpen: Bool
    private let width: CGFloat
    private let content: Content

    public init(isOpen: Binding<Bool>, width: CGFloat = 280, @ViewBuilder content: () -> Content) {
        self._isOpen = isOpen
        self.width = width
        self.content = content()
    }

    private func close() {
        withAnimation(reduceMotion ? nil : theme.animation.standard()) { isOpen = false }
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            if isOpen {
                theme.colors.scrim
                    .opacity(theme.colors.overlayAlpha)
                    .ignoresSafeArea()
                    .onTapGesture(perform: close)
                    .accessibilityElement()
                    .accessibilityLabel(theme.strings.closeMenu)
                    .accessibilityHint(theme.strings.closeMenuHint)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction(.default, close)
                    .accessibilitySortPriority(-1)
                    .transition(.opacity)

                content
                    .frame(width: width)
                    .frame(maxHeight: .infinity)
                    .background(theme.colors.surface.ignoresSafeArea())
                    // One shadow for the panel, not one for each row in it.
                    .compositingGroup()
                    .themedElevation(theme.elevation.lg)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(theme.strings.sideMenu)
                    .transition(reduceMotion ? .identity : .move(edge: .leading))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(reduceMotion ? nil : theme.animation.standard(), value: isOpen)
        .accessibilityAction(.escape, close)
    }
}

/// Presents a `SideMenu` over the whole screen when `isOpen` is true.
public extension View {
    @MainActor
    func sideMenu<MenuContent: View>(
        isOpen: Binding<Bool>,
        width: CGFloat = 280,
        @ViewBuilder content: @escaping () -> MenuContent
    ) -> some View {
        modifier(OverlayPresenter(isPresented: isOpen) { isVisible in
            SideMenu(
                isOpen: Binding(get: { isVisible }, set: { if !$0 { isOpen.wrappedValue = false } }),
                width: width,
                content: content
            )
            .accessibilityAddTraits(.isModal)
        })
    }
}
