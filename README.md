# syzygy-ui-ios

[![Version](https://img.shields.io/badge/Version-3.5.7-2F6FED.svg)](CHANGELOG.md)
[![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://www.swift.org)
[![Platform](https://img.shields.io/badge/iOS-17%2B-000000?logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![CI](https://github.com/Syzygy-Hub/syzygy-ui-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/Syzygy-Hub/syzygy-ui-ios/actions/workflows/ci.yml)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-dark-2400.png">
  <img src="https://raw.githubusercontent.com/Syzygy-Hub/.github/main/brand/assets/banners/syzygy-banner-light-2400.png" alt="Syzygy" width="500">
</picture>

The cross-platform design system layer of the Syzygy ecosystem — providing SyzygyTheme, runtime theme switching, and UI components across iOS, Android, React Native and Flutter.

Production-ready SwiftUI component library with semantic design tokens, Dark Mode, Dynamic Type, and no third-party dependencies.

## About

syzygy-ui-ios is the design system for Syzygy iOS apps: themes with light, dark and high-contrast variants, design tokens and ready-made components. It depends on Foundation only and is usable without adopting Core, Services or AI.

### Ecosystem

`syzygy-ui-ios` is the design system layer. It depends on `syzygy-foundation-ios` only and is usable without adopting Core, Services or AI.

Full ecosystem architecture: [ecosystem-fragment.md](https://github.com/Syzygy-Hub/.github/blob/main/docs/ecosystem-fragment.md)

## Platforms

| Platform | Min Version | Package Manager | Status |
|---|---|---|---|
| iOS | 17.0+ (macOS 14.0+) | SPM | ✅ Supported |

## Requirements

- iOS 17+
- Swift 6
- Xcode 16+

## Installation

### Swift Package Manager
In Xcode: File → Add Package Dependencies

Paste: https://github.com/Syzygy-Hub/syzygy-ui-ios

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Syzygy-Hub/syzygy-ui-ios", from: "3.5.7"),
]
```

## Architecture

**Module structure:**

- `syzygy-ui-ios` — one library target with `Components`, `Theme`, `Tokens` and `Formatting`

**Depends on:** syzygy-foundation-ios

**Used by:** apps, such as syzygy-base-ios

## Components

Components by category, plus 6 `AnyTransition` helpers.

- **Buttons**: PrimaryButton (with loading state), SecondaryButton, DestructiveButton, GhostButton, IconButton, FloatingActionButton
- **Cards**: CardView
- **Badges**: Badge
- **Inputs**: TextInput (with optional character counter), SecureInput, SearchInput (debounced, with clear button), ToggleSwitch, CheckboxInput, RadioButtonInput, SliderInput, Dropdown (optionally searchable), SegmentedControl (single- or multi-select; stacked at accessibility text sizes), QuantityStepper, TextArea, OTPInput (autofill and paste; takes the keyboard when tapped), TagInput (MultiSelect chip entry), DatePickerField, TimePickerField, FormField (generic label/content/error/helper wrapper), PasswordStrengthIndicator, PhoneInput (country-code menu), CurrencyInput (locale-aware, `Double?` value)
- **Display**: Avatar, DividerLine, Chip, ListRow, SectionHeader, LazyImageView, CountBadge, AvatarGroup, StatsCard (aka MetricCard), StarRatingView (editable or read-only), PageControl (aka DotIndicator; read-only page dots syncing with `PagerView`), Accordion (managed group of expandable sections, single- or multi-open), Timeline (aka ActivityFeed; connected-line event list, leading or trailing icon alignment), ColorSwatch (circle/square color preview with optional label and selected state)
- **Feedback**: LoadingView, EmptyStateView, ToastView, ProgressBar, PullToRefresh, ErrorStateView, SkeletonView, CircularProgress (determinate + indeterminate), InlineAlert (aka Banner), Snackbar, NetworkStatusBanner (`NWPathMonitor`-backed self-detecting offline banner, auto-dismissing — see cross-platform note below), ConfirmDialog (+ `.confirmDialog(isPresented:...)` modifier, shown in a `ModalDialog`)
- **Overlay**: ModalDialog (+ `.modal(isPresented:)` view modifier), BottomSheet (+ `.bottomSheet(isPresented:)` view modifier), ActionSheet (+ `.actionSheet(isPresented:actions:)` view modifier), Popover (+ `.styledPopover(isPresented:)` view modifier), Tooltip (+ `.tooltip(_:)` view modifier)
- **Navigation**: BackButton, TabBar, AppBar, FloatingTabBar (with or without labels), SideMenu (aka Drawer), StepIndicator (aka WizardSteps; stacked at accessibility text sizes), Breadcrumbs
- **State and data**: LoadStateView, PagedList, FormattedDateText, SyzygyDateFormatter, FormValidation
- **Layout**: KeyboardAvoidingScrollView, PagerView (swipeable paged content — reports the current page index for you to use as local state or feed into a navigator, as needed; PagerView is a presentational paged-content component, not a navigation element), AdaptiveStack (a row from `breakpoint` up, else a column; as tall as its content), FlowLayout, StickyHeader, SafeAreaWrapper (configurable-edges safe-area API), LabeledDivider (centered/leading/trailing label breaking a `DividerLine`)
- **Transitions**: `AnyTransition.slideTransition(_:)`, `.crossFadeTransition`, `.slideVerticalTransition(_:)`, `.modalPresentationTransition`, `.scaleTransition`, `.fadeThroughTransition`

### Design tokens

Static tokens live under `Tokens/`, for example `UIColorToken.primary` and `UISpacing.md`.

**Colors**

`SyzygyColors` and `UIColorToken` read `Tokens/GeneratedColorTokens.swift`, generated from the organisation's [colour file](https://github.com/Syzygy-Hub/.github/blob/main/engineering/tooling/tokens/colors.json). Do not edit it by hand.

| Token | Light | Dark |
|---|---|---|
| `primary` | `#5B52C4` | `#ADA7F0` |
| `destructive` | `#C42B2B` | `#FF8A80` |
| `success` | `#146C51` | `#5FD3A8` |
| `warning` | `#8F5200` | `#FFC266` |
| `background` | `#F4F4F8` | `#000000` |
| `surface` | `#FFFFFF` | `#1C1C1E` |
| `textPrimary` | `#1C1C1E` | `#F2F2F7` |
| `textSecondary` | `#55555C` | `#B4B4BA` |

**Typography (`UIFontToken`)**

| Token | Description |
|---|---|
| `largeTitle` | 34pt bold, `.largeTitle` text style |
| `display` | Same as `largeTitle` |
| `title` | `.title`, semibold |
| `headline` | `.headline` |
| `body` | `.body` |
| `callout` | `.callout` |
| `subheadline` | `.subheadline` |
| `footnote` | `.footnote` |
| `caption` | `.caption` |

**Spacing (`UISpacing`)**

| Token | Value |
|---|---|
| `xxs` | 2 |
| `xs` | 4 |
| `sm` | 8 |
| `md` | 16 |
| `lg` | 24 |
| `xl` | 32 |
| `xxl` | 48 |
| `xxxl` | 64 |

**Corner Radius (`UIRadius`)**

| Token | Value |
|---|---|
| `xs` | 2 |
| `sm` | 4 |
| `md` | 8 |
| `lg` | 16 |
| `xl` | 24 |
| `full` | 9999 (pill/capsule shapes) |

**Elevation (`UIElevation`)**

Each level is a shadow spec (radius, y-offset, opacity), applied via `.elevation(_:)`.

| Token | Radius | Y-offset | Opacity |
|---|---|---|---|
| `none` | 0 | 0 | 0 |
| `sm` | 4 | 1 | 0.08 |
| `md` | 8 | 2 | 0.12 |
| `lg` | 16 | 4 | 0.16 |

**Opacity (`UIOpacity`)**

| Token | Value |
|---|---|
| `disabled` | 0.38 |
| `secondary` | 0.60 |
| `overlay` | 0.54 |

**Border Width (`UIBorderWidth`)**

| Token | Value |
|---|---|
| `thin` | 0.5 |
| `regular` | 1 |
| `thick` | 2 |

**Icon Size (`UIIconSize`)**

| Token | Value |
|---|---|
| `sm` | 16 |
| `md` | 20 |
| `lg` | 24 |
| `xl` | 32 |

**Animation (`UIAnimation`)**

| Duration | Value (seconds) |
|---|---|
| `fast` | 0.15 |
| `normal` | 0.3 |
| `slow` | 0.5 |

| Easing | Maps to |
|---|---|
| `standard(_:)` | `.easeInOut(duration:)` |
| `decelerate(_:)` | `.easeOut(duration:)` |
| `accelerate(_:)` | `.easeIn(duration:)` |
| `spring(_:)` | `.spring(duration:)` |

## Usage

### Basics

```swift
import syzygy_ui_ios

// Design tokens
Text("Hello")
    .font(UIFontToken.title)
    .foregroundStyle(UIColorToken.primary)

// Components
PrimaryButton("Get Started") { /* handle tap */ }

TextInput(label: "Email", text: $email, placeholder: "you@example.com")

CardView {
    Text("Your content here")
}
```

### Theming

`syzygy-ui-ios` ships a runtime theming system — a runtime-swappable snapshot of all visual tokens (colors, radius, spacing, typography, elevation, animation) injected through the SwiftUI `Environment`.

**Wrapping your app**

```swift
import syzygy_ui_ios

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            SyzygyThemeProvider { _ in
                ContentView()
            }
        }
    }
}
```

Components follow the system light/dark appearance and update live.

**Your brand colours**

Copy the light and dark themes, change what you need and pass both. The app still switches with the system:

```swift
var lightColors = SyzygyColors.light
lightColors.primary = Color(red: 0.0, green: 0.45, blue: 0.35)
var darkColors = SyzygyColors.dark
darkColors.primary = Color(red: 0.45, green: 0.85, blue: 0.7)

SyzygyThemeProvider(
    lightTheme: .light.with(colors: lightColors),
    darkTheme: .dark.with(colors: darkColors)
) { _ in
    ContentView()
}
```

Check your colours' contrast against the matching `on…` colours.

**One fixed theme, or switching at runtime**

A theme other than `.default` always wins:

```swift
SyzygyThemeProvider { $theme in
    ContentView()
    Button("High contrast") { theme = .highContrast }
    Button("Follow system") { theme = .default }
}
```

| Theme | Description |
|---|---|
| `.default` | Follows the system, using the provider's light and dark themes |
| `.light`, `.dark` | Fixed brand palettes |
| `.highContrast` | Higher contrast, heavier type, square corners |

`.syzygyTheme(_:)` overrides the theme for one subtree.

**Built-in text**

```swift
var strings = SyzygyStrings.default
strings.retry = "Réessayer"
ContentView().syzygyTheme(.default.with(strings: strings))
```

### Forms, screens and paging

```swift
import SyzygyFoundation
import syzygy_ui_ios

// Loading, empty, error or content, from one LoadState.
LoadStateView(state, retry: reload) { profile in
    Text(profile.name)
}

// Asks for the next page when the last row appears. Join pages with appendPage.
PagedList(pages, loadNext: loadNext, retry: retry) { item in
    Text(item.title)
}

// Shows a rule's first message once the value changes, or at once with showErrors.
FormField(label: "Email", value: email, rules: [EmailRule()], showErrors: submitted) {
    TextField("Email", text: $email)
}

// Shown only while your detector reports disconnected.
NetworkStatusBanner(provider: connectivity)
```

`ErrorStateView(error:retryAction:)` takes any `SyzygyError`.

- The load-state view shows loading, empty, error or content; an error over a kept value shows a small notice above it. Retry is offered only for errors Foundation calls retryable.
- The paged list asks for the next page once for each page value it is given, and again for a new one, also after a reload. Join pages with Foundation `appendPage`.
- The form field shows a rule's first message once the value changes, or at once when you set its show-errors flag. An explicit error wins; `""` counts as none.

### Dates

`SyzygyDateFormatter(locale:timeZone:)` implements Foundation `DateFormatting`; `FormattedDateText` shows a formatted date and `DatePickerField(label:date:formatter:style:)` takes any `DateFormatting`. Relative dates say "now" under one minute ("just now" from `SyzygyStrings`), then count whole minutes, hours and days.

### Logging and tracking

Nothing is logged or tracked unless you pass a logger or an analytics provider. A button records only when it has a tracking name that is not empty or only white space; its title is never used.

```swift
PrimaryButton("Buy", trackingName: "buy", logger: logger, analytics: analytics) { buy() }
LazyImageView(url: url, logger: logger, analytics: analytics)
```

### Images

`LazyImageView` loads `http` and `https` addresses that have a host and no leading white space, within 15 seconds and up to 10 MB, following up to 5 redirects. Any 2xx status is success and an HTTP status error is not retried. A logged failure carries the `host` and the `reason`, never the full address.

### Inputs

`TextInput`, `SecureInput`, `SearchInput` and the other inputs take bindings; `OTPInput` supports autofill and paste, and `CurrencyInput` is locale-aware with a `Double?` value. Phone numbers are grouped by dial code for display while the field is not focused. Any Unicode decimal digit counts and is shown as ASCII; a number starting with "+" is returned unchanged. `PhoneNumberParser` holds the parsing.

## Platform Notes

Static tokens live under `Tokens/`; `.syzygyTheme(_:)` and `SyzygyThemeProvider` use the SwiftUI `Environment`.

**PagerView — placement note**: PagerView is a presentational paged-content component, not a navigation element. It is listed under **Layout** for that reason — wire its `onPageChange` output into your own navigator if you want navigation semantics.

**NetworkStatusBanner — cross-platform note**: On iOS and Android, `NetworkStatusBanner` self-detects connectivity via first-party OS APIs (`NWPathMonitor` / `ConnectivityManager`) and requires no `isOffline` prop. On iOS it can also follow your own Foundation `ConnectivityProvider`. On React Native and Flutter, real network detection requires a third-party package that this library deliberately does not bundle, so the banner is controlled/presentational — pass `isOffline` from your own network state.

## Contributing

Contributions are welcome. Please follow the [Syzygy engineering standards](https://github.com/Syzygy-Hub/.github/tree/main/engineering/standards) when submitting pull requests.

### Tests

`swift test` runs on macOS. Typing tests and reference pictures run on an iOS Simulator:

```sh
xcodebuild test -scheme syzygy-ui-ios -destination 'platform=iOS Simulator,name=iPhone 17'
```

The pictures belong to the iPhone 17 simulator on iOS 27.0 and are skipped anywhere else.

To record the pictures again, set `TEST_RUNNER_SYZYGY_RECORD_SNAPSHOTS=1` on that command.

## Releases

1. Set the version in `syzygy.yml` and `SyzygyUI.version`, and add a `## [x.y.z] - YYYY-MM-DD` section to `CHANGELOG.md`.
2. Run `swift build` and `swift test`, then merge to `main` and wait for CI to pass.
3. Push a bare version tag (no `v`) on that commit:
```sh
git tag 3.5.7
git push origin 3.5.7
```
4. `release.yml` checks that CI passed and that the tag matches `syzygy.yml`, then creates the GitHub release from the CHANGELOG entry. Swift Package Manager needs no further publishing.

See the [Syzygy Release Standard](https://github.com/Syzygy-Hub/.github/blob/main/engineering/standards/release-standard.md).

### Upgrading to 3.5.0

3.5.0 has breaking changes (colours, inputs, merged components). Each has a migration note in [CHANGELOG.md](CHANGELOG.md).

## License

MIT, [Ayush Kumar Sethi](https://github.com/aks5686). See [LICENSE](LICENSE).
