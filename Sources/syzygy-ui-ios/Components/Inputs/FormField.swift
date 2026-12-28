import SwiftUI
import SyzygyFoundation

/// A generic composable field wrapper: a label, an arbitrary content slot,
/// and an optional error or helper message below it. Error text takes
/// precedence over helper text when both are provided.
@MainActor
public struct FormField<Content: View>: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    private let errorMessage: String?
    private let helperText: String?
    private let content: Content
    /// Set by the validating initialiser only.
    private var value: FieldValue?
    private var ruleMessages: [String] = []
    private var showErrors = false
    @State private var hasChanged = false

    public init(
        label: String,
        errorMessage: String? = nil,
        helperText: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label
        self.errorMessage = errorMessage
        self.helperText = helperText
        self.content = content()
    }

    /// A field validated by Foundation rules. It shows the first message once `value` has
    /// changed, or at once when `showErrors` is true (set it on submit). `errorMessage` still wins.
    public init<Value: Equatable>(
        label: String,
        value: Value,
        rules: [any ValidationRule<Value>],
        showErrors: Bool = false,
        errorMessage: String? = nil,
        helperText: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.init(label: label, errorMessage: errorMessage, helperText: helperText, content: content)
        self.value = FieldValue(value)
        self.ruleMessages = FormValidation.messages(for: value, rules: rules)
        self.showErrors = showErrors
    }

    private var shownError: String? {
        FormValidation.visibleMessage(
            explicit: errorMessage,
            ruleMessages: ruleMessages,
            hasChanged: hasChanged,
            showErrors: showErrors
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityAddTraits(.isHeader)

            content

            if let message = shownError {
                Text(message)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.destructive)
                    .accessibilityLabel("\(theme.strings.error): \(message)")
            } else if let helperText {
                Text(helperText)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .onChange(of: value) { _, _ in hasChanged = true }
    }
}
