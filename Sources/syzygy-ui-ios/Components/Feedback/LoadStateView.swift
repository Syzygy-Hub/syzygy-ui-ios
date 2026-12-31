import SwiftUI
import SyzygyFoundation

/// The screen for a Foundation `LoadState`: loading, empty, error, or your content.
/// With a value the content stays up during a refresh, with a small notice if it failed,
/// and a retry button when the error is retryable.
@MainActor
public struct LoadStateView<Value, Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let state: LoadState<Value>
    private let retry: (() -> Void)?
    private let content: (Value) -> Content

    public init(
        _ state: LoadState<Value>,
        retry: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Value) -> Content
    ) {
        self.state = state
        self.retry = retry
        self.content = content
    }

    public var body: some View {
        if let value = state.value {
            VStack(spacing: theme.spacing.sm) {
                if let error = state.error {
                    InlineAlert(message: error.message, variant: .error)
                    if let retry = ErrorStateView.retry(for: error, action: retry) {
                        SecondaryButton(theme.strings.retry, action: retry)
                    }
                }
                content(value)
            }
        } else {
            NoValueView(state: state, retry: retry)
        }
    }
}

/// What to show while there is no value to show.
enum NoValuePhase: Equatable {
    case loading
    case empty
    case failed

    init<Value>(_ state: LoadState<Value>) {
        if state.error != nil {
            self = .failed
        } else if state.isLoading {
            self = .loading
        } else {
            self = .empty
        }
    }
}

struct NoValueView<Value>: View {
    @Environment(\.syzygyTheme) private var theme

    let state: LoadState<Value>
    let retry: (() -> Void)?

    var body: some View {
        switch NoValuePhase(state) {
        case .loading:
            LoadingView()
        case .empty:
            EmptyStateView(
                systemImage: "tray",
                title: theme.strings.emptyTitle,
                subtitle: theme.strings.emptyMessage
            )
        case .failed:
            if let error = state.error {
                ErrorStateView(error: error, retryAction: retry)
            }
        }
    }
}
