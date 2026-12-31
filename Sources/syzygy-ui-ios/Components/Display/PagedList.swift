import SwiftUI
import SyzygyFoundation

/// A scrolling list of a paged `LoadState` that asks for the next page when its last row
/// appears. It asks once for each page it is given, and again after a failure or a reload.
/// Join the pages with Foundation's `appendPage`.
@MainActor
public struct PagedList<Item, ID: Hashable, Row: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let state: LoadState<Page<Item>>
    private let id: KeyPath<Item, ID>
    private let loadNext: () -> Void
    private let retry: () -> Void
    private let row: (Item) -> Row

    /// The page the next one was last asked after, so one answer is not asked for twice.
    @State private var askedAfter: PagePosition?

    /// - Parameters:
    ///   - loadNext: Load the page after the current one. Move the state to `loading` first.
    ///   - retry: Load again after a failure. Nothing else is asked for until you do.
    public init(
        _ state: LoadState<Page<Item>>,
        id: KeyPath<Item, ID>,
        loadNext: @escaping () -> Void,
        retry: @escaping () -> Void,
        @ViewBuilder row: @escaping (Item) -> Row
    ) {
        self.state = state
        self.id = id
        self.loadNext = loadNext
        self.retry = retry
        self.row = row
    }

    public var body: some View {
        Group {
            if let page = state.value {
                list(page)
            } else {
                NoValueView(state: state, retry: retry)
            }
        }
        .onChange(of: PagePosition.isForgotten(by: state)) { _, forgotten in
            if forgotten { askedAfter = nil }
        }
    }

    private func list(_ page: Page<Item>) -> some View {
        let lastID = page.items.last?[keyPath: id]
        let position = PagePosition.next(after: state, id: id)
        return ScrollView {
            LazyVStack(spacing: theme.spacing.sm) {
                ForEach(page.items, id: id) { item in
                    row(item).modifier(NextPageTrigger(
                        state: NextPageTrigger.State(isLast: item[keyPath: id] == lastID, position: position),
                        askedAfter: $askedAfter,
                        loadNext: loadNext
                    ))
                }
                footer
            }
        }
    }

    @ViewBuilder private var footer: some View {
        if state.isLoading {
            LoadingView()
        } else if let error = state.error {
            VStack(spacing: theme.spacing.sm) {
                InlineAlert(message: error.message, variant: .error)
                SecondaryButton(theme.strings.retry, action: retry)
            }
        }
    }
}

extension PagedList where Item: Identifiable, ID == Item.ID {
    public init(
        _ state: LoadState<Page<Item>>,
        loadNext: @escaping () -> Void,
        retry: @escaping () -> Void,
        @ViewBuilder row: @escaping (Item) -> Row
    ) {
        self.init(state, id: \.id, loadNext: loadNext, retry: retry, row: row)
    }
}

/// Asks for the next page when the last row appears, or when a page that may be followed
/// arrives while that row is still on screen. Applied to every row, so none changes identity.
private struct NextPageTrigger: ViewModifier {
    struct State: Equatable {
        let isLast: Bool
        /// `nil` when nothing may be asked for.
        let position: PagePosition?
    }

    let state: State
    @Binding var askedAfter: PagePosition?
    let loadNext: () -> Void

    @SwiftUI.State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .onAppear {
                isVisible = true
                ask(state)
            }
            .onDisappear { isVisible = false }
            // Uses the new value: the closure's own copy of `state` is the old one.
            .onChange(of: state) { _, new in
                if isVisible { ask(new) }
            }
    }

    private func ask(_ state: State) {
        guard state.isLast, let position = state.position, position != askedAfter else { return }
        askedAfter = position
        loadNext()
    }
}

/// Where a list stands when it may ask for more: which page value it holds.
struct PagePosition: Equatable {
    let pageNumber: Int
    let itemCount: Int
    let totalCount: Int
    /// Tells apart pages of the same size, such as before and after a reload.
    let items: Int

    /// `nil` unless loaded with more to come: never while loading or after a failure.
    static func next<Item, ID: Hashable>(after state: LoadState<Page<Item>>, id: KeyPath<Item, ID>) -> PagePosition? {
        guard case .loaded(let page) = state, page.hasNextPage else { return nil }
        var hasher = Hasher()
        for item in page.items { hasher.combine(item[keyPath: id]) }
        return PagePosition(
            pageNumber: page.pageNumber,
            itemCount: page.items.count,
            totalCount: page.totalCount,
            items: hasher.finalize()
        )
    }

    /// Whether what was asked for is forgotten: after a failure, and when the list starts over.
    static func isForgotten<Item>(by state: LoadState<Page<Item>>) -> Bool {
        state.error != nil || state.value == nil
    }
}
