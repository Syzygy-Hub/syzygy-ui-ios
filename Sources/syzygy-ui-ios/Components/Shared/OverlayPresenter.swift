import SwiftUI

/// Presents an overlay over the whole screen, whichever view the modifier is
/// attached to, keeping it mounted while its exit animation runs.
///
/// `overlay` receives `true` while the content should be on screen.
struct OverlayPresenter<Overlay: View>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var isPresented: Bool
    let overlay: (Bool) -> Overlay

    @State private var isMounted = false
    @State private var isVisible = false

    init(isPresented: Binding<Bool>, @ViewBuilder overlay: @escaping (Bool) -> Overlay) {
        self._isPresented = isPresented
        self.overlay = overlay
    }

    private var motion: Animation? { reduceMotion ? nil : .easeInOut(duration: 0.2) }

    func body(content: Content) -> some View {
        host(content)
            .onChange(of: isPresented, initial: true) { _, presented in
                if presented {
                    if isMounted {
                        withAnimation(motion) { isVisible = true }
                    } else {
                        setMounted(true)
                    }
                } else if isMounted {
                    withAnimation(motion) {
                        isVisible = false
                    } completion: {
                        if !isPresented { setMounted(false) }
                    }
                }
            }
    }

    private var layer: some View {
        ZStack { overlay(isVisible) }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear { withAnimation(motion) { isVisible = isPresented } }
    }

    @ViewBuilder
    private func host(_ content: Content) -> some View {
        #if os(iOS)
        content.fullScreenCover(isPresented: Binding(
            get: { isMounted },
            set: { if !$0 { isMounted = false; isVisible = false; isPresented = false } }
        )) {
            layer.presentationBackground(.clear)
        }
        #else
        content.overlay { if isMounted { layer } }
        #endif
    }

    /// Mounts or unmounts without the system's slide-up animation.
    private func setMounted(_ mounted: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isMounted = mounted
            if !mounted { isVisible = false }
        }
    }
}
