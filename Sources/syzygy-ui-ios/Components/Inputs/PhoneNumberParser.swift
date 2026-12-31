import Foundation

/// Reads and formats phone numbers. Pure; no digits are ever dropped below the limit.
public enum PhoneNumberParser {
    /// The longest number allowed by E.164.
    public static let maxDigits = 15

    /// Keeps the digits and one leading "+", up to `maxDigits` digits. Any Unicode decimal digit
    /// counts and is returned in ASCII; superscripts and other numerals are not digits.
    public static func sanitize(_ input: String) -> String {
        var result = ""
        var count = 0
        for scalar in input.unicodeScalars {
            if let digit = decimalDigit(scalar) {
                guard count < maxDigits else { continue }
                result += String(digit)
                count += 1
            } else if isPlus(scalar), result.isEmpty {
                result = "+"
            }
        }
        return result
    }

    /// US-style grouping, "(555) 123 - 4567", for up to ten digits without "+".
    /// Anything longer or international is returned unchanged.
    public static func format(_ number: String) -> String {
        let characters = Array(sanitize(number))
        guard !characters.isEmpty, characters.first != "+", characters.count <= 10 else {
            return String(characters)
        }
        switch characters.count {
        case 1...3: return "(\(String(characters))"
        case 4...6: return "(\(String(characters[..<3]))) \(String(characters[3...]))"
        default: return "(\(String(characters[..<3]))) \(String(characters[3..<6])) - \(String(characters[6...]))"
        }
    }

    /// Groups a number for the country of `dialCode`, one space between groups; `+1` as
    /// `format(_:)`. A number whose first character that is not white space or "(" is "+" (or the
    /// full-width plus), and one longer than the country allows (10 digits for `+1`, `+44` and `+91`,
    /// otherwise `maxDigits`), are returned exactly as given. Text with no digits gives "".
    public static func format(_ number: String, dialCode: String) -> String {
        let limit = ["+1", "+44", "+91"].contains(dialCode) ? 10 : maxDigits
        let first = number.unicodeScalars.first { !$0.properties.isWhitespace && $0 != "(" }
        let digitCount = number.unicodeScalars.filter { decimalDigit($0) != nil }.count
        // Returned exactly as given: nothing is cut or tidied.
        guard digitCount <= limit, first.map(isPlus) != true else { return number }
        // A "+" after other text is not an international prefix.
        let digits = sanitize(number).filter { $0 != "+" }
        switch dialCode {
        case "+1": return format(digits)
        case "+44": return grouped(digits, sizes: digits.hasPrefix("20") ? [2, 4, 4] : [4, 6])
        case "+91": return grouped(digits, sizes: [5, 5])
        default:
            var rest = Substring(digits)
            var groups: [Substring] = []
            while rest.count > 4 {
                groups.append(rest.prefix(3))
                rest = rest.dropFirst(3)
            }
            groups.append(rest)
            return groups.joined(separator: " ")
        }
    }

    private static func decimalDigit(_ scalar: Unicode.Scalar) -> Int? {
        guard scalar.properties.numericType == .decimal else { return nil }
        return scalar.properties.numericValue.map { Int($0) }
    }

    private static func isPlus(_ scalar: Unicode.Scalar) -> Bool {
        scalar == "+" || scalar == "\u{FF0B}"
    }

    /// Splits into groups of `sizes`, which together cover the longest number allowed.
    private static func grouped(_ digits: String, sizes: [Int]) -> String {
        var rest = Substring(digits)
        var groups: [Substring] = []
        for size in sizes where !rest.isEmpty {
            groups.append(rest.prefix(size))
            rest = rest.dropFirst(size)
        }
        return groups.joined(separator: " ")
    }
}
