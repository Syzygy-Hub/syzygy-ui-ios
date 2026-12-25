import SwiftUI

/// A shimmering placeholder shape (rectangle or circle) to stand in for a
/// target component while its content loads. Still when Reduce Motion is on.
@MainActor
public struct SkeletonView: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public enum Shape: Sendable {
        /// `nil` uses the theme's small radius.
        case rectangle(cornerRadius: CGFloat? = nil)
        case circle
    }

    private let shape: Shape
    private let width: CGFloat?
    private let height: CGFloat?

    @State private var phase: CGFloat = -1

    /// Pass `height: nil` to fill the space offered.
    public init(shape: Shape = .rectangle(), width: CGFloat? = nil, height: CGFloat? = 16) {
        self.shape = shape
        self.width = width
        self.height = height
    }

    public var body: some View {
        content
            .frame(width: width, height: height)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch shape {
        case .rectangle(let cornerRadius):
            filled(RoundedRectangle(cornerRadius: cornerRadius ?? theme.radius.sm))
        case .circle:
            filled(Circle())
        }
    }

    private func filled<S: SwiftUI.Shape>(_ outline: S) -> some View {
        outline
            .fill(theme.colors.surfaceTertiary)
            .overlay {
                if !reduceMotion {
                    shimmer.clipShape(outline)
                }
            }
    }

    private var shimmer: some View {
        GeometryReader { geometry in
            LinearGradient(
                colors: [.clear, theme.colors.surface.opacity(0.6), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geometry.size.width * 0.6)
            .offset(x: phase * geometry.size.width * 1.5)
        }
    }
}
