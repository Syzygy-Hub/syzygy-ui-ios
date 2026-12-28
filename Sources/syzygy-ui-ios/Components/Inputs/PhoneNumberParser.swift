import Foundation

/// Reads and formats phone numbers. Pure; no digits are ever dropped below the limit.
public enum PhoneNumberParser {
    /// The longest number allowed by E.164.
    public static let maxDigits = 15

    /// Keeps the digits and one leading "+", up to `maxDigits` digits.
    public static func sanitize(_ input: String) -> String {
        var result = ""
        var count = 0
        for character in input {
            if let digit = character.wholeNumberValue, character.isNumber, count < maxDigits {
                result += String(digit)
                count += 1
            } else if character == "+" || character == "\u{FF0B}", result.isEmpty {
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
    /// `format(_:)`. Numbers starting with "+" and numbers longer than the country allows
    /// (10 digits for `+1`, `+44` and `+91`, otherwise `maxDigits`) are returned exactly as given.
    public static func format(_ number: String, dialCode: String) -> String {
        let limit = ["+1", "+44", "+91"].contains(dialCode) ? 10 : maxDigits
        let digitCount = number.filter { $0.isNumber && $0.wholeNumberValue != nil }.count
        let digits = sanitize(number)
        // Returned exactly as given: nothing is cut or tidied.
        guard digitCount <= limit, !digits.hasPrefix("+") else { return number }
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
