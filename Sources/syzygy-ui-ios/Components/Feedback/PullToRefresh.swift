import SwiftUI

/// A scrollable container with native pull-to-refresh wired to an async handler.
@available(iOS 17, macOS 10.15, *)
@MainActor
public struct PullToRefresh<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme
    private let content: Content
    private let onRefresh: () async -> Void

    public init(onRefresh: @escaping () async -> Void, @ViewBuilder content: () -> Content) {
        self.onRefresh = onRefresh
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            content
        }
        .tint(theme.colors.primary)
        .refreshable {
            await onRefresh()
        }
    }
}
