import Foundation
import SyzygyFoundation

/// The platform's locale-aware date formatting behind Foundation's `DateFormatting`.
public struct SyzygyDateFormatter: DateFormatting {
    public var locale: Locale
    public var timeZone: TimeZone

    public init(locale: Locale = .autoupdatingCurrent, timeZone: TimeZone = .autoupdatingCurrent) {
        self.locale = locale
        self.timeZone = timeZone
    }

    public func format(timestamp: SyzygyTimestamp, style: SyzygyDateStyle, now: SyzygyTimestamp) -> String {
        let date = timestamp.date
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        switch style {
        case .short:
            formatter.dateStyle = .short
        case .medium:
            formatter.dateStyle = .medium
        case .time:
            formatter.timeStyle = .short
        case .relative:
            let relative = RelativeDateTimeFormatter()
            relative.locale = locale
            return relative.localizedString(for: date, relativeTo: now.date)
        }
        return formatter.string(from: date)
    }
}

extension SyzygyTimestamp {
    init(_ date: Date) {
        self.init(millisecondsSinceEpoch: Int64(date.timeIntervalSince1970 * 1000))
    }
}
