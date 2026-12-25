import SwiftUI

/// A star rating. Bind `rating`, or pass `onRatingChanged`, to let the user
/// change it; with neither it only shows the value.
@MainActor
public struct StarRatingView: View {
    @Environment(\.syzygyTheme) private var theme

    @Binding private var rating: Int
    private let maxRating: Int
    private let onRatingChanged: ((Int) -> Void)?
    private let isReadOnly: Bool

    public init(rating: Binding<Int>, maxRating: Int = 5, onRatingChanged: ((Int) -> Void)? = nil) {
        self._rating = rating
        self.maxRating = max(maxRating, 1)
        self.onRatingChanged = onRatingChanged
        self.isReadOnly = false
    }

    /// The caller owns the value: update it from `onRatingChanged`.
    public init(rating: Int, maxRating: Int = 5, onRatingChanged: ((Int) -> Void)? = nil) {
        self._rating = .constant(rating)
        self.maxRating = max(maxRating, 1)
        self.onRatingChanged = onRatingChanged
        self.isReadOnly = onRatingChanged == nil
    }

    func select(_ value: Int) {
        guard !isReadOnly else { return }
        let chosen = Swift.min(Swift.max(value, 0), maxRating)
        rating = chosen
        onRatingChanged?(chosen)
    }

    public var body: some View {
        HStack(spacing: isReadOnly ? theme.spacing.xs : 0) {
            ForEach(1...maxRating, id: \.self) { star in
                if isReadOnly {
                    image(for: star)
                } else {
                    Button {
                        select(star)
                    } label: {
                        image(for: star)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.strings.format(theme.strings.rating, ["value": rating, "max": maxRating]))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: select(rating + 1)
            case .decrement: select(rating - 1)
            @unknown default: break
            }
        }
    }

    private func image(for star: Int) -> some View {
        Image(systemName: star <= rating ? "star.fill" : "star")
            .foregroundStyle(star <= rating ? theme.colors.warning : theme.colors.textSecondary)
    }
}
