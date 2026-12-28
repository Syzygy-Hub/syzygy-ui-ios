import SwiftUI
import SyzygyFoundation

/// A timestamp written through a `DateFormatting`.
@MainActor
public struct FormattedDateText: View {
    @Environment(\.syzygyTheme) private var theme

    private let timestamp: SyzygyTimestamp
    private let style: SyzygyDateStyle
    private let formatter: any DateFormatting
    private let now: SyzygyTimestamp?

    /// - Parameter now: What `.relative` counts from; the current time when `nil`.
    public init(
        _ timestamp: SyzygyTimestamp,
        style: SyzygyDateStyle = .medium,
        formatter: any DateFormatting = SyzygyDateFormatter(),
        now: SyzygyTimestamp? = nil
    ) {
        self.timestamp = timestamp
        self.style = style
        self.formatter = formatter
        self.now = now
    }

    var text: String {
        formatter.format(timestamp: timestamp, style: style, now: now ?? .now())
    }

    public var body: some View {
        Text(text)
            .font(theme.typography.body)
            .foregroundStyle(theme.colors.textPrimary)
    }
}
