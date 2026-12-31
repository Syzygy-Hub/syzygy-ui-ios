import SwiftUI

/// A row of boxes for a one-time code or PIN.
///
/// One field sits behind the boxes, so system autofill and paste fill every box,
/// backspace removes the last digit and clearing `code` clears them all. It takes the
/// keyboard when it is tapped, not when it appears.
@MainActor
public struct OTPInput: View {
    @Environment(\.syzygyTheme) private var theme

    private let length: Int
    @Binding private var code: String
    @State private var text: String
    @FocusState private var isFocused: Bool

    public init(length: Int = 6, code: Binding<String>) {
        self.length = max(length, 1)
        self._code = code
        self._text = State(initialValue: OneTimeCode.sanitize(code.wrappedValue, length: length))
    }

    public var body: some View {
        boxes
            .accessibilityHidden(true)
            .overlay {
                TextField("", text: $text)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    #endif
                    .focused($isFocused)
                    // The field's own text is invisible; the boxes draw the digits.
                    .foregroundStyle(Color.clear)
                    .tint(Color.clear)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .accessibilityLabel(theme.strings.oneTimeCode)
                    .accessibilityValue(code.map(String.init).joined(separator: " "))
            }
            .onChange(of: text) { _, typed in
                let clean = OneTimeCode.sanitize(typed, length: length)
                if typed != clean { text = clean }
                if code != clean { code = clean }
            }
            .onChange(of: code) { _, newValue in
                if text != newValue { text = OneTimeCode.sanitize(newValue, length: length) }
            }
    }

    private var boxes: some View {
        let digits = Array(text)
        let current = min(digits.count, length - 1)
        return HStack(spacing: theme.spacing.sm) {
            ForEach(0..<length, id: \.self) { index in
                let isCurrent = isFocused && index == current
                Text(index < digits.count ? String(digits[index]) : " ")
                    .font(theme.typography.title)
                    .foregroundStyle(theme.colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: 48, minHeight: 52)
                    .background(theme.colors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: theme.radius.sm)
                            .stroke(
                                isCurrent ? theme.colors.focus : theme.colors.border,
                                lineWidth: isCurrent ? UIBorderWidth.thick : UIBorderWidth.regular
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
            }
        }
    }
}
