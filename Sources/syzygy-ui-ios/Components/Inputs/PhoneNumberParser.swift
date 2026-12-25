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
}
