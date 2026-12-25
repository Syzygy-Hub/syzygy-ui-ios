import SwiftUI

/// Asynchronously loads a remote image, showing a `SkeletonView` while loading
/// and a fallback glyph if there is no URL or the load fails. A new URL loads again.
@MainActor
public struct LazyImageView: View {
    @Environment(\.syzygyTheme) private var theme

    private let url: URL?
    private let contentMode: ContentMode
    private let accessibilityText: String?
    private let isDecorative: Bool

    public init(
        url: URL?,
        contentMode: ContentMode = .fill,
        accessibilityLabel: String? = nil,
        isDecorative: Bool = false
    ) {
        self.url = url
        self.contentMode = contentMode
        self.accessibilityText = accessibilityLabel
        self.isDecorative = isDecorative
    }

    public var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: contentMode)
                    case .failure:
                        fallback
                    default:
                        SkeletonView(height: nil)
                    }
                }
                // A new identity, so an earlier failure is not kept.
                .id(url)
            } else {
                fallback
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel(accessibilityText ?? theme.strings.image)
        .accessibilityHidden(isDecorative)
    }

    private var fallback: some View {
        ZStack {
            theme.colors.surfaceSecondary
            Image(systemName: "photo")
                .foregroundStyle(theme.colors.textSecondary)
        }
    }
}
