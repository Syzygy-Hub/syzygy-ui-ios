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
            return relativeText(milliseconds: timestamp.millisecondsSinceEpoch - now.millisecondsSinceEpoch)
        }
        return formatter.string(from: date)
    }

    /// "now" under one minute, then whole minutes, hours and days; never weeks, months or years.
    private func relativeText(milliseconds: Int64) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        let minutes = Int(milliseconds / 60_000)
        let components: DateComponents
        if minutes == 0 {
            formatter.dateTimeStyle = .named
            components = DateComponents(second: 0)
        } else if abs(minutes) < 60 {
            components = DateComponents(minute: minutes)
        } else if abs(minutes) < 24 * 60 {
            components = DateComponents(hour: minutes / 60)
        } else {
            components = DateComponents(day: minutes / (24 * 60))
        }
        return formatter.localizedString(from: components)
    }
}

extension SyzygyTimestamp {
    init(_ date: Date) {
        self.init(millisecondsSinceEpoch: Int64(date.timeIntervalSince1970 * 1000))
    }
}
