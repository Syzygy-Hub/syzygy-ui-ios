import SwiftUI

/// A small floating label revealed near its anchor on long-press. iOS touch
/// devices have no hover, so this uses `.onLongPressGesture`; on macOS it
/// also reveals on hover.
public extension View {
    @MainActor
    func tooltip(_ text: String) -> some View {
        modifier(TooltipModifier(text: text))
    }
}

@MainActor
private struct TooltipModifier: ViewModifier {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let text: String
    @State private var isVisible = false
    @State private var showCount = 0

    private func setVisible(_ visible: Bool) {
        withAnimation(reduceMotion ? nil : theme.animation.standard(theme.animation.duration.fast)) {
            isVisible = visible
        }
    }

    func body(content: Content) -> some View {
        content
            .simultaneousGesture(LongPressGesture(minimumDuration: 0.4).onEnded { _ in
                showCount += 1
                setVisible(true)
            })
            #if os(macOS)
            .onHover { setVisible($0) }
            #endif
            .task(id: showCount) {
                guard showCount > 0 else { return }
                try? await Task.sleep(nanoseconds: UInt64(theme.animation.duration.slow * 3 * 1_000_000_000))
                if !Task.isCancelled { setVisible(false) }
            }
            .overlay(alignment: .top) {
                // A zero-height line on the anchor's top edge; the bubble sits above it.
                Color.clear
                    .frame(height: 0)
                    .overlay(alignment: .bottom) {
                        if isVisible {
                            TooltipBubble(text: text)
                                .fixedSize()
                                .padding(.bottom, theme.spacing.xs)
                                .transition(.opacity)
                                .accessibilityHidden(true)
                        }
                    }
                    .allowsHitTesting(false)
            }
            .zIndex(isVisible ? 1 : 0)
            .accessibilityHint(text)
    }
}

/// The tooltip's label, drawn with the inverse surface pair.
@MainActor
struct TooltipBubble: View {
    @Environment(\.syzygyTheme) private var theme
    let text: String

    var body: some View {
        Text(text)
            .font(theme.typography.caption)
            .foregroundStyle(theme.colors.textInverse)
            .padding(.horizontal, theme.spacing.sm)
            .padding(.vertical, theme.spacing.xs)
            .background(theme.colors.textPrimary)
            .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
    }
}
