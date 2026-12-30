#if os(iOS)
import SwiftUI
import Testing
import UIKit
@testable import syzygy_ui_ios

/// Edits the UIKit text fields behind the inputs, so the SwiftUI bindings and
/// change handlers run as they do in an app. iOS only.
@Suite("Typing into inputs", .serialized)
@MainActor
struct HostedInputTests {
    private let english = Locale(identifier: "en_US")

    @Test func currencyTypingClearingAndOutsideChanges() async throws {
        let box = Box<Double?>(nil)
        let host = Host(Bound(box: box) { CurrencyInput(label: "Price", value: $0, locale: english) })
        try await host.type("12.")
        #expect(try host.textField().text == "12.")
        #expect(box.value == 12)
        try await host.type("999")
        #expect(try host.textField().text == "12.99")
        #expect(box.value == 12.99)
        try await host.deleteBackward(5)
        #expect(box.value == nil)
        box.value = 7.5
        await host.settle()
        #expect(try host.textField().text == "7.5")
        box.value = nil
        await host.settle()
        #expect(try host.textField().text?.isEmpty == true)
    }

    @Test func currencyKeepsAnUnroundedOutsideValue() async throws {
        let box = Box<Double?>(1.2345)
        let host = Host(Bound(box: box) { CurrencyInput(label: "Price", value: $0, locale: english) })
        await host.settle()
        box.value = 9.8765
        await host.settle()
        #expect(box.value == 9.8765)
    }

    @Test func phoneTypingPastTenDigitsAndClearing() async throws {
        let box = Box("")
        let host = Host(Bound(box: box) {
            PhoneInput(label: "Phone", selectedCountry: .constant(PhoneCountry.defaultCountries[0]), digits: $0)
        })
        try await host.type("5551234567")
        #expect(box.value == "5551234567")
        #expect(try host.textField().text == "5551234567")
        try await host.type("89")
        #expect(box.value == "555123456789")
        #expect(try host.textField().text == "555123456789")
        try await host.deleteBackward(12)
        #expect(box.value.isEmpty)
        try await host.type("+919876543210")
        #expect(box.value == "+919876543210")
        box.value = "5550001111"
        await host.settle()
        #expect(try host.textField().text == "(555) 000 - 1111")
    }

    @Test func oneTimeCodePasteBackspaceAndClear() async throws {
        let box = Box("")
        let host = Host(Bound(box: box) { OTPInput(code: $0) })
        await host.settle()
        let field = try host.textField()
        #expect(field.textContentType == .oneTimeCode)
        try await host.setText("12-34 567")
        #expect(box.value == "123456")
        try await host.deleteBackward()
        #expect(box.value == "12345")
        box.value = ""
        await host.settle()
        #expect(field.text?.isEmpty == true)
        try await host.type("9")
        #expect(box.value == "9")
    }

    @Test func oneTimeCodeLeavesTheKeyboardClosed() async throws {
        let host = Host(OTPInput(code: .constant("")))
        await host.settle()
        await host.settle()
        #expect(try !host.textField().isFirstResponder)
    }

    @Test func textInputBindsBothWays() async throws {
        let box = Box("")
        let host = Host(Bound(box: box) { TextInput(label: "Name", text: $0) })
        try await host.type("Ada")
        #expect(box.value == "Ada")
        box.value = "Grace"
        await host.settle()
        #expect(try host.textField().text == "Grace")
    }

    @Test func secureInputHidesText() async throws {
        let box = Box("")
        let host = Host(Bound(box: box) { SecureInput(label: "Password", text: $0) })
        try await host.type("pw")
        #expect(box.value == "pw")
        #expect(try host.textField().isSecureTextEntry)
    }

    @Test(arguments: [false, true])
    func secureInputNeverCorrectsOrCapitalizes(isRevealed: Bool) async throws {
        // An app's own settings around the field do not turn them on again.
        let host = Host(
            SecureInput(label: "Password", text: .constant("pw"), isRevealed: isRevealed)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled(false)
        )
        await host.settle()
        let field = try host.textField()
        #expect(field.isSecureTextEntry == !isRevealed)
        #expect(field.autocorrectionType == .no)
        #expect(field.autocapitalizationType == UITextAutocapitalizationType.none)
    }

    @Test func searchWaitsThenReportsOnce() async throws {
        let box = Box("")
        var searches: [String] = []
        let host = Host(Bound(box: box) {
            SearchInput(text: $0, debounceInterval: .milliseconds(600)) { searches.append($0) }
        })
        try await host.type("abc")
        await eventually { !searches.isEmpty }
        #expect(searches == ["abc"])
    }
}
#endif
