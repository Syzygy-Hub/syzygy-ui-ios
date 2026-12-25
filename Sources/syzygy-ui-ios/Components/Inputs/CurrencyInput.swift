import SwiftUI

public enum CurrencySymbolPosition {
    case prefix
    case suffix
}

/// A numeric field with a currency symbol. `value` is `nil` while the field is
/// empty. What the user types is never reordered or reformatted; see
/// `CurrencyParser` for how it is read.
@MainActor
public struct CurrencyInput: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    private let symbol: String
    private let symbolPosition: CurrencySymbolPosition
    @Binding private var value: Double?
    @State private var field: CurrencyFieldState

    /// - Parameters:
    ///   - currencyCode: Sets the number of fraction digits. Defaults to the locale's currency.
    ///   - symbol: Defaults to the currency's symbol in the locale.
    public init(
        label: String,
        value: Binding<Double?>,
        currencyCode: String? = nil,
        symbol: String? = nil,
        symbolPosition: CurrencySymbolPosition = .prefix,
        locale: Locale = .current
    ) {
        let code = currencyCode ?? locale.currency?.identifier ?? "USD"
        self.label = label
        self._value = value
        self.symbol = symbol ?? Self.symbol(for: code, locale: locale)
        self.symbolPosition = symbolPosition
        self._field = State(initialValue: CurrencyFieldState(
            value: value.wrappedValue,
            locale: locale,
            fractionDigits: CurrencyParser.fractionDigits(forCurrencyCode: code)
        ))
    }

    private static func symbol(for code: String, locale: Locale) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.currencyCode = code
        return formatter.currencySymbol ?? code
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            HStack(spacing: theme.spacing.xxs) {
                if symbolPosition == .prefix { symbolText }

                TextField(
                    label,
                    text: $field.text,
                    prompt: themedPrompt(theme.strings.currencyPlaceholder, theme)
                )
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textPrimary)
                .tint(theme.colors.primary)
                .frame(minHeight: 44)
                .accessibilityLabel("\(label), \(symbol)")

                if symbolPosition == .suffix { symbolText }
            }
            .padding(.horizontal, theme.spacing.sm)
            .fieldChrome()
        }
        .onChange(of: field.text) { _, typed in
            field.textChanged(typed)
            if value != field.value { value = field.value }
        }
        .onChange(of: value) { _, newValue in
            if newValue != field.value { field.externalChange(newValue) }
        }
    }

    private var symbolText: some View {
        Text(symbol)
            .font(theme.typography.body)
            .foregroundStyle(theme.colors.textSecondary)
            .accessibilityHidden(true)
    }
}
