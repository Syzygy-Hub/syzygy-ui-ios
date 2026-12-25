import Foundation

/// Turns typed currency text into a number. Pure and locale-aware.
///
/// The locale's decimal separator marks the fraction. The other of "." and ","
/// is grouping, except when it appears once and is followed by one or two digits
/// at the end of the text, in which case it is a decimal.
public enum CurrencyParser {
    public struct Result: Equatable, Sendable {
        /// The text to keep in the field. What was typed, minus anything that is
        /// not part of a number and any fraction digits beyond the limit.
        public let text: String
        /// The number, or `nil` when there are no digits.
        public let value: Double?

        public init(text: String, value: Double?) {
            self.text = text
            self.value = value
        }
    }

    public static func parse(_ input: String, locale: Locale = .current, fractionDigits: Int = 2) -> Result {
        let decimal: Character = locale.decimalSeparator == "," ? "," : "."
        let other: Character = decimal == "," ? "." : ","
        var grouping: Set<Character> = [other, " ", "\u{00A0}", "\u{202F}", "'", "\u{2019}", "\u{066C}"]
        if let separator = locale.groupingSeparator?.first { grouping.insert(separator) }
        grouping.remove(decimal)

        var kept: [Character] = []
        var hasDecimal = false
        for character in input {
            if character.wholeNumberValue != nil, character.isNumber {
                kept.append(character)
            } else if character == decimal || character == "\u{066B}" {
                if !hasDecimal { kept.append(decimal) }
                hasDecimal = true
            } else if grouping.contains(character) {
                kept.append(character)
            } else if character == "-", kept.isEmpty {
                kept.append(character)
            }
        }

        // Which character splits the whole part from the fraction?
        var split = kept.firstIndex(of: decimal)
        if split == nil, kept.filter({ $0 == other }).count == 1, let index = kept.firstIndex(of: other) {
            let tail = kept[(index + 1)...]
            if (1...2).contains(tail.count), tail.allSatisfy(\.isNumber) { split = index }
        }

        // Limit the fraction. Only a real decimal separator truncates the text, so
        // that "1,25" can still be completed to "1,250".
        if let index = kept.firstIndex(of: decimal) {
            var digits = 0
            var limited = Array(kept[..<index])
            if fractionDigits > 0 {
                limited.append(decimal)
                for character in kept[(index + 1)...] where character.isNumber && digits < fractionDigits {
                    limited.append(character)
                    digits += 1
                }
            }
            kept = limited
            split = kept.firstIndex(of: decimal)
        }

        func digits<S: Sequence>(_ characters: S) -> String where S.Element == Character {
            characters.compactMap { $0.wholeNumberValue.map(String.init) }.joined()
        }
        let whole = digits(split.map { kept[..<$0] } ?? kept[...])
        let fraction = String(digits(split.map { kept[($0 + 1)...] } ?? [][...]).prefix(max(fractionDigits, 0)))

        var value: Double?
        if !whole.isEmpty || !fraction.isEmpty {
            let sign = kept.first == "-" ? "-" : ""
            value = Double("\(sign)\(whole.isEmpty ? "0" : whole).\(fraction.isEmpty ? "0" : fraction)")
        }
        return Result(text: String(kept), value: value)
    }

    /// The field text for a value set by the app. No grouping, so editing it is safe.
    public static func format(_ value: Double?, locale: Locale = .current, fractionDigits: Int = 2) -> String {
        guard let value, value.isFinite else { return "" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = locale
        formatter.usesGroupingSeparator = false
        formatter.maximumFractionDigits = fractionDigits
        return formatter.string(from: NSNumber(value: value)) ?? ""
    }

    /// The number of fraction digits a currency uses, for example 2 for USD and 0 for JPY.
    public static func fractionDigits(forCurrencyCode code: String) -> Int {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")
        formatter.currencyCode = code
        return formatter.maximumFractionDigits
    }
}

/// What a `CurrencyInput` holds: its text and the value it reports.
struct CurrencyFieldState: Equatable {
    var text: String
    var value: Double?
    let locale: Locale
    let fractionDigits: Int

    init(value: Double?, locale: Locale, fractionDigits: Int) {
        self.locale = locale
        self.fractionDigits = fractionDigits
        self.value = value
        self.text = CurrencyParser.format(value, locale: locale, fractionDigits: fractionDigits)
    }

    /// Handles any change of the field's text, typed or written by `externalChange`.
    mutating func textChanged(_ input: String) {
        // Text written for an outside value must not round that value.
        text = input
        guard input != CurrencyParser.format(value, locale: locale, fractionDigits: fractionDigits) else { return }
        userTyped(input)
    }

    mutating func userTyped(_ input: String) {
        let result = CurrencyParser.parse(input, locale: locale, fractionDigits: fractionDigits)
        text = result.text
        value = result.value
    }

    /// The app changed the value. The text is rewritten only if it means something else.
    mutating func externalChange(_ newValue: Double?) {
        value = newValue
        if CurrencyParser.parse(text, locale: locale, fractionDigits: fractionDigits).value != newValue {
            text = CurrencyParser.format(newValue, locale: locale, fractionDigits: fractionDigits)
        }
    }
}
