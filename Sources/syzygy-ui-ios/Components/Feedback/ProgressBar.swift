import SwiftUI

/// A determinate linear progress indicator.
@MainActor
public struct ProgressBar: View {
    @Environment(\.syzygyTheme) private var theme

    private let progress: Double

    public init(progress: Double) {
        self.progress = Self.clamped(progress)
    }

    /// Keeps progress in 0...1; a value that is not a number counts as 0.
    static func clamped(_ progress: Double) -> Double {
        progress.isNaN ? 0 : min(max(progress, 0), 1)
    }

    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: theme.radius.full)
                    .fill(theme.colors.border)

                RoundedRectangle(cornerRadius: theme.radius.full)
                    .fill(theme.colors.primary)
                    .frame(width: geometry.size.width * progress)
            }
        }
        .frame(height: 8)
        .accessibilityElement()
        .accessibilityLabel(theme.strings.progress)
        .accessibilityValue(theme.strings.format(theme.strings.percent, ["value": Int(progress * 100)]))
    }
}
