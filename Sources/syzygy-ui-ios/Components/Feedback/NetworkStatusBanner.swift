import SwiftUI
#if canImport(Network)
import Network
#endif

/// Observes device connectivity via Apple's first-party `Network` framework
/// (`NWPathMonitor`) rather than a third-party reachability library, keeping
/// this package's zero-third-party-dependency goal intact.
@available(iOS 17, macOS 10.15, *)
@MainActor
public final class NetworkStatusMonitor: ObservableObject {
    @Published public private(set) var isConnected = true

    #if canImport(Network)
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "syzygy-ui-ios.NetworkStatusMonitor")
    #endif

    public init() {
        #if canImport(Network)
        monitor.pathUpdateHandler = { [weak self] path in
            let isSatisfied = path.status == .satisfied
            Task { @MainActor in
                self?.update(isSatisfied: isSatisfied)
            }
        }
        monitor.start(queue: queue)
        #endif
    }

    /// The first path update arrives as soon as monitoring starts, so an app
    /// launched offline reports it straight away.
    func update(isSatisfied: Bool) {
        if isConnected != isSatisfied { isConnected = isSatisfied }
    }

    deinit {
        #if canImport(Network)
        monitor.cancel()
        #endif
    }
}

/// A banner shown automatically when the device is offline , anchored to the top or bottom edge, that auto-dismisses
/// once connectivity returns. `manualOverride` lets a consumer force-show
/// (`true`), force-hide (`false`), or defer to real network state (`nil`) —
/// useful for previews and tests.
public enum NetworkStatusBannerAlignment {
    case top
    case bottom
}

@MainActor
public struct NetworkStatusBanner: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let alignment: NetworkStatusBannerAlignment
    private let manualOverride: Bool?
    @StateObject private var monitor = NetworkStatusMonitor()

    public init(alignment: NetworkStatusBannerAlignment = .top, manualOverride: Bool? = nil) {
        self.alignment = alignment
        self.manualOverride = manualOverride
    }

    private var isOffline: Bool {
        Self.isOffline(manualOverride: manualOverride, isConnected: monitor.isConnected)
    }

    static func isOffline(manualOverride: Bool?, isConnected: Bool) -> Bool {
        !(manualOverride ?? isConnected)
    }

    public var body: some View {
        VStack {
            if alignment == .bottom { Spacer() }

            if isOffline {
                HStack(spacing: theme.spacing.sm) {
                    Image(systemName: "wifi.slash")
                        .accessibilityHidden(true)
                    Text(theme.strings.noConnection)
                        .font(theme.typography.subheadline)
                }
                .foregroundStyle(theme.colors.onDestructive)
                .padding(theme.spacing.sm)
                .frame(maxWidth: .infinity)
                .background(theme.colors.destructive)
                .transition(reduceMotion ? .identity
                    : .move(edge: alignment == .top ? .top : .bottom).combined(with: .opacity))
                .accessibilityElement(children: .combine)
            }

            if alignment == .top { Spacer() }
        }
        .animation(reduceMotion ? nil : theme.animation.standard(), value: isOffline)
    }
}
