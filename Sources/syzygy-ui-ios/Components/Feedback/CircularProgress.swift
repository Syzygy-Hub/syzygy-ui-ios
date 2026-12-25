import SwiftUI

/// A circular progress indicator. Pass `progress` (0...1) for a determinate
/// partial ring, or `nil` for a continuously spinning indeterminate mode.
@MainActor
public struct CircularProgress: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let progress: Double?
    private let lineWidth: CGFloat

    public init(progress: Double? = nil, lineWidth: CGFloat = 4) {
        self.progress = progress.map(ProgressBar.clamped)
        self.lineWidth = lineWidth
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(theme.colors.border, lineWidth: lineWidth)

            if let progress {
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(theme.colors.primary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(reduceMotion ? nil : theme.animation.standard(), value: progress)
            } else {
                SpinningArc(lineWidth: lineWidth, isStill: reduceMotion)
            }
        }
        .frame(width: 32, height: 32)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(progress == nil ? theme.strings.loading : theme.strings.progress)
        .accessibilityValue(progress.map {
            theme.strings.format(theme.strings.percent, ["value": Int($0 * 100)])
        } ?? "")
        .accessibilityAddTraits(.updatesFrequently)
    }
}

/// Owns its rotation so it starts again each time it appears.
@MainActor
private struct SpinningArc: View {
    @Environment(\.syzygyTheme) private var theme
    let lineWidth: CGFloat
    let isStill: Bool
    @State private var isSpinning = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.25)
            .stroke(theme.colors.primary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .rotationEffect(.degrees(isSpinning ? 360 : 0))
            .animation(isStill ? nil : .linear(duration: 0.9).repeatForever(autoreverses: false), value: isSpinning)
            .onAppear { isSpinning = !isStill }
    }
}
