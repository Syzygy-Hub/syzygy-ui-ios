import SwiftUI
import SyzygyFoundation

/// Asynchronously loads a remote image, showing a `SkeletonView` while loading
/// and a fallback glyph if there is no URL or the load fails. A new URL loads again.
///
/// Only `http` and `https` addresses with a host load, redirects included (5 at most), within
/// 15 seconds and up to 10 MB.
@MainActor
public struct LazyImageView: View {
    @Environment(\.syzygyTheme) private var theme

    private let url: URL?
    private let contentMode: ContentMode
    private let accessibilityText: String?
    private let isDecorative: Bool
    private var request = ImageRequest()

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

    /// An image view that records a failed load: a warning to `logger` and `image_load_failed`
    /// to `analytics`, each with the `host` and the `reason` only.
    public init(
        url: URL?,
        contentMode: ContentMode = .fill,
        accessibilityLabel: String? = nil,
        isDecorative: Bool = false,
        logger: (any LoggerProtocol)?,
        analytics: (any AnalyticsProvider)? = nil
    ) {
        self.init(
            url: url,
            contentMode: contentMode,
            accessibilityLabel: accessibilityLabel,
            isDecorative: isDecorative
        )
        request.logger = logger
        request.analytics = analytics
    }

    public var body: some View {
        Group {
            if let url {
                RemoteImage(url: url, request: request, contentMode: contentMode) { fallback }
                    // A new identity, so an earlier image or failure is not kept.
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

private struct RemoteImage<Fallback: View>: View {
    let url: URL
    let request: ImageRequest
    let contentMode: ContentMode
    @ViewBuilder let fallback: Fallback

    @State private var outcome: ImageRequest.Outcome?

    var body: some View {
        Group {
            switch outcome {
            case .loaded(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            case .failed:
                fallback
            case .cancelled, nil:
                SkeletonView(height: nil)
            }
        }
        .task {
            switch outcome {
            case .loaded, .failed: return
            case .cancelled, nil: outcome = await request.load(url)
            }
        }
    }
}
