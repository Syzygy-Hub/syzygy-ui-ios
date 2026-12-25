import SwiftUI
import Testing
@testable import syzygy_ui_ios

/// The "ui" cases of engineering/conformance/ui.json, named by their ids.
@Suite("Conformance")
@MainActor
struct ConformanceTests {
    private func value(_ typed: String, _ locale: String) -> Double? {
        CurrencyParser.parse(typed, locale: Locale(identifier: locale), fractionDigits: 2).value
    }

    @Test("dot-locale-grouping")
    func dotLocaleGrouping() { #expect(value("1,250", "en_US") == 1250) }

    @Test("dot-locale-comma-decimal")
    func dotLocaleCommaDecimal() { #expect(value("12,50", "en_US") == 12.5) }

    @Test("comma-locale")
    func commaLocale() { #expect(value("1.250,75", "de_DE") == 1250.75) }

    @Test("trailing-separator")
    func trailingSeparator() {
        let result = CurrencyParser.parse("12.", locale: Locale(identifier: "en_US"))
        #expect(result == CurrencyParser.Result(text: "12.", value: 12))
    }

    @Test("order-kept")
    func orderKept() {
        var field = CurrencyFieldState(value: nil, locale: Locale(identifier: "en_US"), fractionDigits: 2)
        for digit in "1234567" { field.textChanged(field.text + String(digit)) }
        #expect(field.text == "1234567")
        #expect(field.value == 1_234_567)
    }

    @Test("fraction-limit")
    func fractionLimit() { #expect(value("1.999", "en_US") == 1.99) }

    @Test("empty-is-none")
    func emptyIsNone() {
        #expect(value("", "en_US") == nil)
        var field = CurrencyFieldState(value: 42, locale: Locale(identifier: "en_US"), fractionDigits: 2)
        field.textChanged("")
        #expect(field.value == nil)
    }

    @Test("international-kept")
    func internationalKept() {
        #expect(PhoneNumberParser.sanitize("+91 98765 43210") == "+919876543210")
    }

    @Test("max-fifteen")
    func maxFifteen() {
        #expect(PhoneNumberParser.sanitize("12345678901234567") == "123456789012345")
    }

    @Test("paste-strips")
    func pasteStrips() { #expect(OneTimeCode.sanitize("12-34 567", length: 6) == "123456") }

    @Test("values-from-file")
    func valuesFromFile() {
        #expect(hex(SyzygyColors.light.primary) == "#5B52C4")
        #expect(hex(SyzygyColors.default.primary).count == 7)
    }

    @Test("dark-values")
    func darkValues() { #expect(hex(SyzygyColors.dark.primary) == "#ADA7F0") }
}
