import SwiftUI
import Testing
@testable import syzygy_ui_ios

private let english = Locale(identifier: "en_US")
private let german = Locale(identifier: "de_DE")

@Suite("Currency parsing")
struct CurrencyBehaviourTests {
    private func typing(_ text: String, locale: Locale = english, digits: Int = 2) -> CurrencyFieldState {
        var field = CurrencyFieldState(value: nil, locale: locale, fractionDigits: digits)
        for character in text { field.textChanged(field.text + String(character)) }
        return field
    }

    @Test func trailingZerosSurvive() {
        #expect(typing("10.0").text == "10.0")
        #expect(typing("10.50").text == "10.50")
        #expect(typing("10.50").value == 10.5)
    }

    @Test func extraFractionDigitsAreRefused() {
        #expect(typing("1.999").text == "1.99")
    }

    @Test func groupingCanBeTypedThrough() {
        #expect(typing("1,250").text == "1,250")
        #expect(typing("1,250").value == 1250)
        #expect(typing("12,345,678").value == 12_345_678)
    }

    @Test func commaLocaleTyping() {
        #expect(typing("12,5", locale: german).value == 12.5)
        #expect(typing("12.50", locale: german).value == 12.5)
        #expect(typing("1.250", locale: german).value == 1250)
        #expect(typing("1,999", locale: german).text == "1,99")
    }

    @Test func wholeNumberCurrency() {
        #expect(CurrencyParser.fractionDigits(forCurrencyCode: "JPY") == 0)
        #expect(CurrencyParser.fractionDigits(forCurrencyCode: "USD") == 2)
        #expect(typing("12.5", digits: 0).text == "125" || typing("12.5", digits: 0).value == 12)
        #expect(typing("1,250", digits: 0).value == 1250)
    }

    @Test func pastedTextWithSymbol() {
        #expect(CurrencyParser.parse("$1,234.50", locale: english).value == 1234.5)
        #expect(CurrencyParser.parse("abc", locale: english) == .init(text: "", value: nil))
        #expect(CurrencyParser.parse(".", locale: english).value == nil)
        #expect(CurrencyParser.parse(".5", locale: english).value == 0.5)
    }

    @Test func externalValueUpdatesTheText() {
        var field = typing("12.50")
        field.externalChange(12.5)
        #expect(field.text == "12.50")
        field.externalChange(2000)
        #expect(field.text == "2000")
        field.textChanged(field.text)
        #expect(field.value == 2000)
        field.externalChange(nil)
        #expect(field.text.isEmpty)
    }

    @Test func externalValueIsNotRounded() {
        var field = typing("1")
        field.externalChange(12.3456)
        field.textChanged(field.text)
        #expect(field.value == 12.3456)
    }
}

@Suite("Phone, code and selection logic")
@MainActor
struct LogicTests {
    @Test func phoneKeepsOnePlusAndAllDigits() {
        #expect(PhoneNumberParser.sanitize("++44 (20) 7946+0958") == "+442079460958")
        #expect(PhoneNumberParser.sanitize("") == "")
        #expect(PhoneNumberParser.sanitize("55555501234") == "55555501234")
    }

    @Test func phoneFormattingNeverLosesDigits() {
        for length in 0...15 {
            let number = String("123456789012345".prefix(length))
            #expect(PhoneNumberParser.sanitize(PhoneNumberParser.format(number)) == number)
        }
        #expect(PhoneNumberParser.format("5551234567") == "(555) 123 - 4567")
        #expect(PhoneNumberParser.format("+919876543210") == "+919876543210")
    }

    @Test func oneTimeCodeCleaning() {
        #expect(OneTimeCode.sanitize("", length: 6) == "")
        #expect(OneTimeCode.sanitize("Your code is 4821.", length: 6) == "4821")
    }

    @Test func stepperStaysInRange() {
        #expect(QuantityStepper.stepped(98, by: 5, in: 0...99) == 99)
        #expect(QuantityStepper.stepped(1, by: -5, in: 0...99) == 0)
    }

    @Test func segmentedSelection() {
        #expect(SegmentedControl<String>.toggled(["a"], "b", multiSelect: false) == ["b"])
        #expect(SegmentedControl<String>.toggled(["a"], "b", multiSelect: true) == ["a", "b"])
        #expect(SegmentedControl<String>.toggled(["a", "b"], "a", multiSelect: true) == ["b"])
    }

    @Test func tagsAreTrimmedAndUnique() {
        #expect(TagInput.tagToAdd("  swift ", to: []) == "swift")
        #expect(TagInput.tagToAdd("swift", to: ["swift"]) == nil)
        #expect(TagInput.tagToAdd("   ", to: []) == nil)
    }

    @Test func dropdownFiltering() {
        let options = ["Apple", "Banana", "Cherry"]
        #expect(Dropdown<String>.filter(options, query: "an", title: { $0 }) == ["Banana"])
        #expect(Dropdown<String>.filter(options, query: "", title: { $0 }) == options)
    }

    @Test func ratingClampsAndReadOnlyIgnoresChanges() {
        var rating = 3
        var reported: [Int] = []
        let binding = Binding(get: { rating }, set: { rating = $0 })
        let input = StarRatingView(rating: binding, onRatingChanged: { reported.append($0) })
        input.select(9)
        input.select(-1)
        #expect(reported == [5, 0])
        StarRatingView(rating: 2).select(5)
        #expect(rating == 0)
        // With only a callback, the requested value is reported for the caller to apply.
        StarRatingView(rating: 2, onRatingChanged: { reported.append($0) }).select(4)
        #expect(reported == [5, 0, 4])
    }

    @Test func passwordStrength() {
        #expect(PasswordStrengthIndicator(password: "abc").strength == .weak)
        #expect(PasswordStrengthIndicator(password: "Abcdefgh1234!").strength == .veryStrong)
    }
}

@Suite("Search debounce")
@MainActor
struct SearchDebouncerTests {
    private func wait() async { try? await Task.sleep(nanoseconds: 200_000_000) }

    @Test func onlyTheLatestTextIsSentOnce() async {
        var sent: [String] = []
        let debouncer = SearchDebouncer()
        for text in ["s", "sw", "swift"] {
            debouncer.textChanged(text, after: 0.05) { sent.append($0) }
        }
        await eventually { !sent.isEmpty }
        #expect(sent == ["swift"])

        // Typing and undoing inside the pause repeats nothing.
        debouncer.textChanged("swif", after: 0.05) { sent.append($0) }
        debouncer.textChanged("swift", after: 0.05) { sent.append($0) }
        await wait()
        #expect(sent == ["swift"])
    }

    @Test func clearingSendsEmptyExactlyOnce() async {
        var sent: [String] = []
        let debouncer = SearchDebouncer(initialText: "coffee")
        debouncer.sendNow("") { sent.append($0) }
        debouncer.textChanged("", after: 0.01) { sent.append($0) }
        await wait()
        #expect(sent == [""])
    }

    @Test func cancelStopsAPendingSearch() async {
        var sent: [String] = []
        let debouncer = SearchDebouncer()
        debouncer.textChanged("a", after: 0.05) { sent.append($0) }
        debouncer.cancel()
        await wait()
        #expect(sent.isEmpty)
    }
}

@Suite("Phone digits shared with the other platforms")
struct PhoneSharedDigitTests {
    private let arabic = "\u{0665}\u{0665}\u{0665}\u{0661}\u{0662}\u{0663}\u{0664}\u{0665}\u{0666}\u{0667}"

    @Test func aLonePlusIsUnchanged() {
        #expect(PhoneNumberParser.format("+", dialCode: "+44") == "+")
    }

    @Test func arabicIndicDigitsWorkInBothFormatters() {
        #expect(PhoneNumberParser.format(arabic) == "(555) 123 - 4567")
        #expect(PhoneNumberParser.format(arabic, dialCode: "+1") == "(555) 123 - 4567")
        #expect(PhoneNumberParser.format(arabic, dialCode: "+44") == "5551 234567")
    }
}
