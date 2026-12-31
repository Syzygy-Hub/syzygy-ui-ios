import SyzygyFoundation

/// Runs Foundation validation rules on a value.
public enum FormValidation {
    /// Every message from every rule that fails, in the order of the rules.
    public static func messages<Value>(for value: Value, rules: [any ValidationRule<Value>]) -> [String] {
        rules.flatMap { $0.validate(value).messages }
    }

    /// What a field shows: an explicit message that is not "" wins; a rule's first message appears once the
    /// value has changed or when `showErrors` is set.
    static func visibleMessage(
        explicit: String?,
        ruleMessages: [String],
        hasChanged: Bool,
        showErrors: Bool
    ) -> String? {
        if let explicit, !explicit.isEmpty { return explicit }
        return hasChanged || showErrors ? ruleMessages.first : nil
    }
}

/// An `Equatable` value of any type, so a field can notice that it changed.
struct FieldValue: Equatable {
    private let base: Any
    private let matches: (Any) -> Bool

    init<Value: Equatable>(_ value: Value) {
        base = value
        matches = { ($0 as? Value) == value }
    }

    static func == (lhs: FieldValue, rhs: FieldValue) -> Bool {
        lhs.matches(rhs.base)
    }
}
