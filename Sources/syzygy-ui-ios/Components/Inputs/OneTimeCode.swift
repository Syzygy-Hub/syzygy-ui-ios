import Foundation

/// Cleans text typed or pasted into a one-time code field.
public enum OneTimeCode {
    /// Digits only, up to `length` of them.
    public static func sanitize(_ input: String, length: Int) -> String {
        let digits = input.compactMap { $0.isNumber ? $0.wholeNumberValue.map(String.init) : nil }
        return digits.prefix(max(length, 0)).joined()
    }
}
