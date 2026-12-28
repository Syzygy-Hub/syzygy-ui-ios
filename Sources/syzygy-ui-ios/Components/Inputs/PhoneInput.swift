import SwiftUI

/// A country shown in `PhoneInput`'s dial code menu.
///
/// `PhoneInput(countries:)` defaults to a small, deliberately minimal starter set of 12
/// real countries with correct flag emoji and dial codes. It is **not**
/// full ISO 3166 coverage — a consumer needing the complete country list
/// should supply their own `[PhoneCountry]`.
public struct PhoneCountry: Identifiable, Hashable, Sendable {
    public var id: String { dialCode + flag }
    public let flag: String
    public let dialCode: String
    public let name: String

    public init(flag: String, dialCode: String, name: String) {
        self.flag = flag
        self.dialCode = dialCode
        self.name = name
    }

    public static let defaultCountries: [PhoneCountry] = [
        PhoneCountry(flag: "🇺🇸", dialCode: "+1", name: "United States"),
        PhoneCountry(flag: "🇨🇦", dialCode: "+1", name: "Canada"),
        PhoneCountry(flag: "🇬🇧", dialCode: "+44", name: "United Kingdom"),
        PhoneCountry(flag: "🇦🇺", dialCode: "+61", name: "Australia"),
        PhoneCountry(flag: "🇩🇪", dialCode: "+49", name: "Germany"),
        PhoneCountry(flag: "🇫🇷", dialCode: "+33", name: "France"),
        PhoneCountry(flag: "🇪🇸", dialCode: "+34", name: "Spain"),
        PhoneCountry(flag: "🇮🇹", dialCode: "+39", name: "Italy"),
        PhoneCountry(flag: "🇯🇵", dialCode: "+81", name: "Japan"),
        PhoneCountry(flag: "🇮🇳", dialCode: "+91", name: "India"),
        PhoneCountry(flag: "🇧🇷", dialCode: "+55", name: "Brazil"),
        PhoneCountry(flag: "🇲🇽", dialCode: "+52", name: "Mexico")
    ]
}

/// A phone number field with a country-code menu.
///
/// `digits` receives the number as typed: digits, with one leading "+" if the
/// user entered it, up to 15 digits. It is empty when the field is cleared.
/// The field groups the number for reading when it is not being edited.
@MainActor
public struct PhoneInput: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    private let countries: [PhoneCountry]
    @Binding private var selectedCountry: PhoneCountry
    @Binding private var digits: String
    @State private var text: String
    /// The number last exchanged with `digits`, to tell outside changes from typing.
    @State private var reported: String
    @FocusState private var isFocused: Bool

    public init(
        label: String,
        selectedCountry: Binding<PhoneCountry>,
        digits: Binding<String>,
        countries: [PhoneCountry] = PhoneCountry.defaultCountries
    ) {
        self.label = label
        self._selectedCountry = selectedCountry
        self._digits = digits
        self.countries = countries
        self._text = State(initialValue: PhoneNumberParser.format(
            digits.wrappedValue,
            dialCode: selectedCountry.wrappedValue.dialCode
        ))
        self._reported = State(initialValue: digits.wrappedValue)
    }

    /// `digits` grouped as `PhoneNumberParser.format(_:)` does, whatever the country. The field
    /// itself shows the grouping of the chosen country.
    public var formattedText: String {
        PhoneNumberParser.format(digits)
    }

    private func grouped(_ number: String) -> String {
        PhoneNumberParser.format(number, dialCode: selectedCountry.dialCode)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            HStack(spacing: theme.spacing.sm) {
                Menu {
                    ForEach(countries) { country in
                        Button {
                            selectedCountry = country
                        } label: {
                            Text("\(country.flag) \(country.dialCode)  \(country.name)")
                        }
                    }
                } label: {
                    Text("\(selectedCountry.flag) \(selectedCountry.dialCode)")
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textPrimary)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(theme.strings.countryCode)
                .accessibilityValue("\(selectedCountry.name), \(selectedCountry.dialCode)")

                TextField(label, text: $text, prompt: themedPrompt(theme.strings.phonePlaceholder, theme))
                    #if os(iOS)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    #endif
                    .focused($isFocused)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textPrimary)
                    .tint(theme.colors.primary)
                    .frame(minHeight: 44)
                    .accessibilityLabel(label)
            }
            .padding(.horizontal, theme.spacing.sm)
            .fieldChrome()
        }
        // The text is never rewritten while the user types: doing so drops keys.
        // It is grouped when the field loses focus or the app sets the number.
        .onChange(of: text) { _, typed in
            let number = PhoneNumberParser.sanitize(typed)
            guard number != reported else { return }
            reported = number
            digits = number
        }
        .onChange(of: digits) { _, newValue in
            guard newValue != reported else { return }
            reported = newValue
            text = isFocused ? newValue : grouped(newValue)
        }
        .onChange(of: isFocused) { _, focused in
            text = focused ? reported : grouped(reported)
        }
        .onChange(of: selectedCountry) { _, _ in
            if !isFocused { text = grouped(reported) }
        }
    }
}
