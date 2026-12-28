import Foundation

/// All built-in English text. Change what you need and put it in the theme:
///
/// ```swift
/// var strings = SyzygyStrings.default
/// strings.retry = "Réessayer"
/// SyzygyThemeProvider(theme: .default.with(strings: strings)) { _ in ContentView() }
/// ```
///
/// Words in braces, such as `{count}`, are replaced with values.
public struct SyzygyStrings: Equatable, Sendable {
    public var back = "Back"
    public var confirm = "Confirm"
    public var cancel = "Cancel"
    public var retry = "Retry"
    public var loading = "Loading"
    public var noConnection = "No internet connection"
    public var search = "Search"
    public var clearSearch = "Clear search"
    public var addTag = "Add a tag"
    public var remove = "Remove {name}"
    public var showPassword = "Show password"
    public var hidePassword = "Hide password"
    public var passwordStrength = "Password strength"
    public var passwordWeak = "Weak"
    public var passwordFair = "Fair"
    public var passwordStrong = "Strong"
    public var passwordVeryStrong = "Very Strong"
    public var decrease = "Decrease"
    public var increase = "Increase"
    public var quantity = "Quantity"
    public var checked = "Checked"
    public var unchecked = "Unchecked"
    public var selected = "Selected"
    public var notSelected = "Not selected"
    public var expanded = "Expanded"
    public var collapsed = "Collapsed"
    public var oneTimeCode = "One-time code"
    public var countryCode = "Country code"
    public var phonePlaceholder = "(555) 123-4567"
    public var currencyPlaceholder = "0"
    public var closeMenu = "Close menu"
    public var closeMenuHint = "Double tap to dismiss the side menu"
    public var sideMenu = "Side menu"
    public var closeDialog = "Close"
    public var progress = "Progress"
    public var percent = "{value} percent"
    public var step = "Step {index} of {count}"
    public var page = "Page {index} of {count}"
    public var star = "{count} star"
    public var stars = "{count} stars"
    public var rating = "Rating: {value} out of {max} stars"
    public var people = "{count} people"
    public var more = "{count} more"
    public var unread = "{count} unread"
    public var new = "New"
    public var avatar = "Avatar"
    public var image = "Image"
    public var colorSwatch = "Color swatch"
    public var info = "Information"
    public var success = "Success"
    public var warning = "Warning"
    public var error = "Error"
    public var trendUp = "Trending up"
    public var trendDown = "Trending down"
    public var trendNeutral = "No change"
    public var somethingWentWrong = "Something went wrong"
    public var emptyTitle = "Nothing here yet"
    public var emptyMessage = "There is nothing to show."

    public init() {}

    public static let `default` = SyzygyStrings()

    func format(_ template: String, _ values: [String: CustomStringConvertible]) -> String {
        values.reduce(template) { result, pair in
            result.replacingOccurrences(of: "{\(pair.key)}", with: pair.value.description)
        }
    }
}
