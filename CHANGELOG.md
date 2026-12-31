# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

---

## [3.5.7] - 2026-12-31

Requires syzygy-foundation-ios. Everything from 3.5.0 is still there.

### Added
- `FormValidation`, and a `FormField` initialiser taking a value and Foundation `ValidationRule`s
- `ErrorStateView(error:)` for a `SyzygyError`, with retry only when the error is retryable
- `NetworkStatusBanner(provider:)` for a Foundation `ConnectivityProvider`
- `LoadStateView` and `PagedList` for Foundation `LoadState` and `Page`
- `SyzygyDateFormatter`, `FormattedDateText`, and a `DatePickerField` initialiser taking a `DateFormatting`
- Optional tracking name, logger and analytics provider on every button, and logger and analytics on `LazyImageView`
- `PhoneNumberParser.format(_:dialCode:)`
- Strings `somethingWentWrong`, `emptyTitle` and `emptyMessage`

### Changed
- Requires Foundation 3.5.7.
- The package now depends on `syzygy-foundation-ios`
- `LazyImageView` loads only `http` and `https`, redirects included. **Other kinds of address, such as `file:` and `data:`, no longer load.** A load is limited to 15 seconds and 10 MB, at most 5 redirects are followed, an address without a host is refused, and a reply that is not 2xx shows the fallback
- `PhoneInput` groups the number for the chosen country
- `PhoneNumberParser` counts any Unicode decimal digit and returns it in ASCII; superscripts and other numerals are no longer digits
- `FormField` treats an explicit `errorMessage` of `""` as none
- `OTPInput` no longer opens the keyboard when it appears; it does when tapped
- `AdaptiveStack` is as tall as its content, so it works in a scroll view. It no longer fills the height it is offered
- Screenshot tests run only on the iPhone 17 simulator on iOS 27.0

### Fixed
- `SecureInput` turns off autocorrection and automatic capitals, also while its text is shown
- `StepIndicator` draws coming steps in a visible colour
- `SegmentedControl` and `StepIndicator` are laid out from top to bottom at accessibility text sizes, so words are no longer broken
- Wrapped titles in `Accordion`, `CheckboxInput` and `RadioButtonInput` start at the leading edge

---

## [3.5.0] - 2026-12-25

### Changed — BREAKING

- **Brand colours.** Every theme and `UIColorToken` now reads one generated token file. Primary is `#5B52C4` (light) and `#ADA7F0` (dark), not `#0066FF`/`#3D8BFF`; most other colours changed too. *Migration:* to keep your own colours, pass `lightTheme:` and `darkTheme:` to `SyzygyThemeProvider`.
- **`.default` follows the system.** Without a theme, or with `.default`, components use `.light` or `.dark`. `SyzygyColors.dark` and `.highContrast` values changed. *Migration:* use `.light` where you relied on a fixed light theme.
- **`CurrencyInput`** takes `Binding<Double?>` (`nil` when empty). `symbol` now defaults to the currency's symbol in the locale, not `"$"`, and fraction digits follow the currency. *Migration:* make your state `Double?`; pass `currencyCode:` if it is not the locale's currency.
- **`PhoneInput.digits`** may start with `+` and holds up to 15 digits (was 10).
- **Merged components.** *Migration:*
  - `LoadingButton(label: t, isLoading: l, action: a)` → `PrimaryButton(t, isLoading: l, action: a)`
  - `ButtonGroup(options: o, selection: $s)` → `SegmentedControl(options: o, selection: $s, title: { $0 })`; multi-select → `SegmentedControl(options: o, selections: $set, title: { $0 })`
  - `CollapsibleView(title: t) { … }` → `Accordion(sections: [AccordionSection(id: t, title: t) { … }])`; `initiallyExpanded: true` → `initiallyExpanded: [t]`
  - `ShimmerView()` → `SkeletonView(height: nil)`; `ShimmerView(cornerRadius: r)` → `SkeletonView(shape: .rectangle(cornerRadius: r), height: nil)`
  - `RatingInput(rating: $n, onChange: f)` → `StarRatingView(rating: $n, onRatingChanged: f)`
  - `SearchableDropdown(label:selection:options:optionTitle:)` → `Dropdown(label:selection:options:searchable: true, optionTitle:)`
  - `BottomNavigationBar(items:selection:)` → `FloatingTabBar(items:selection:showsLabels: false)`
- **`.bottomSheet` and `.actionSheet`** use the system sheet: swipe to dismiss, system dimming.
- **`.modal`, `.confirmDialog` and `.sideMenu`** cover the whole screen, not only the view they are attached to (iOS).
- **Optional parameters instead of fixed English or token defaults:** `SearchInput.placeholder`, `TagInput.placeholder`, `ErrorStateView.retryTitle`, `confirmDialog` labels, `PageControl` colours and `AdaptiveStack.spacing` are now optional. `SkeletonView.height` is optional and `.rectangle(cornerRadius:)` defaults to the theme radius.
- **Foundation dependency removed.** It was never used. *Migration:* add `syzygy-foundation-ios` yourself if you imported it through this package.

### Added

- `SyzygyThemeProvider(lightTheme:darkTheme:)` for your own light and dark themes, switching with the system.
- `SyzygyTheme.light`; `SyzygyColors.light`; theme and colour properties can be changed on a copy.
- `SyzygyStrings` (`theme.strings`) to override all built-in text.
- `CurrencyParser`, `PhoneNumberParser` and `OneTimeCode`.
- `LazyImageView(accessibilityLabel:isDecorative:)`.

### Fixed

- Currency: decimals can be typed, typing is never reformatted, clearing reports empty, outside changes update the field.
- Phone: no cut at 10 digits, clearing reports empty, and no keys lost to reformatting (the number is grouped when the field loses focus, not while typing).
- One-time code: system autofill, paste into all boxes, backspace, clearing.
- Snackbar and tooltip are readable in dark mode; disabled and loading buttons are readable.
- The theme reaches every component, including page dots, shadows, scrims and placeholders.
- `FlowLayout` no longer overlaps the content below it; `KeyboardAvoidingScrollView` no longer leaves a second keyboard-sized gap; the country picker is no longer squeezed into the field.
- Search no longer repeats a request after clearing; `LazyImageView` loads again after a URL change and shows a fallback for no URL.
- Accessibility: labels, values, selected states and actions; 44 pt touch targets; Reduce Motion; large text.

---

## [3.0.0] - 2026-10-06

### Changed — BREAKING

- **Foundation 3.0.0 minimum dependency added**: `syzygy-foundation-ios >=3.0.0` is now required.
- **Radius.xl corrected from 16 to 24** across all token and theme layers (`UIRadius.xl`, `SyzygyRadius.default.xl`, and all theme presets now return 24 instead of 16).

---

## [2.5.0] - 2026-09-04

### Changed

- CI workflow improvements: tags-ignore trigger, lint order fix, Node/runner updates
- Release workflow: added required permissions block

---

## [2.4.0] - 2026-08-05

### Added
- **Theme infrastructure** — 8 new Swift files under `Sources/syzygy-ui-ios/Theme/`:
  - `SyzygyColors` — semantic color snapshot (34 properties); presets: `.default`, `.dark`, `.highContrast`
  - `SyzygyRadius` — corner-radius snapshot; presets: `.default`, `.sharp`
  - `SyzygyTypography` — font snapshot (9 properties); presets: `.default`, `.highContrast`
  - `SyzygySpacing` — spacing snapshot (8 properties); preset: `.default`
  - `SyzygyElevation` — elevation snapshot (CGFloat blur radii); preset: `.default`; `View.themedElevation(_:)` helper
  - `SyzygyAnimation` + `SyzygyAnimationDuration` — animation duration + easing helpers; preset: `.default`
  - `SyzygyTheme` — composite struct (all six above, `Equatable` + `Sendable`); presets: `.default`, `.dark`, `.highContrast`; `.with(...)` mutator
  - `SyzygyThemeProvider` — generic SwiftUI `View` that injects the theme via `@Environment` and exposes a `Binding<SyzygyTheme>` for runtime switching
- `EnvironmentValues.syzygyTheme` key and `View.syzygyTheme(_:)` modifier for component-level overrides

### Changed
- All ~75 component files now read visual tokens from `@Environment(\.syzygyTheme)` instead of static token enums (`UIColorToken`, `UIRadius`, `UISpacing`, `UIFontToken`, `UIElevation`). The static token enums in `Tokens/` are unchanged and remain fully public.
- `BadgeStyle`, `InlineAlert.Variant`, `StatsCard.Trend`, `ToastVariant`, and `PasswordStrengthIndicator.Strength` — color computed properties moved from enum cases (which cannot access `@Environment`) to parent View methods/properties

### Fixed
- `ButtonGroup`: each option now sets `.accessibilityLabel`, `.accessibilityAddTraits(.isButton)`, and `.accessibilityAddTraits(.isSelected)` when selected
- `ActionSheet`: each action row now sets `.accessibilityLabel` and `.accessibilityAddTraits(.isButton)`
- `SideMenu`: scrim overlay now carries `.accessibilityLabel("Close menu")` + `.accessibilityHint("Double tap to dismiss the side menu")`; content wrapper carries `.accessibilityLabel("Side menu")` + `.accessibilityHint("Swipe or tap outside to close")`
- `FloatingActionButton`: `.accessibilityActivationPoint(CGPoint(x: 0.5, y: 0.5))` applied so VoiceOver targets the visual centre

## [2.3.0] - 2026-08-05

### Changed (Breaking)
- **Color token vocabulary alignment** — `UIColorToken` extended to the canonical token set; renamed tokens:
  - `textOnPrimary` → `onPrimary` (all button/badge/navigation components updated)
- **New tokens added**: `onPrimary`, `onError`, `onDestructive`, `onSuccess`, `onWarning`, `onSurface`, `error`, `errorMuted`, `primarySubtle`, `textDisabled`, `textInverse`, `scrim` (Material3 `on*` naming pattern)
- Old `textOnPrimary` removed; 16 component files updated to use new names

### Fixed
- CI `release.yml`: added `VERSION="${VERSION#v}"` defensive strip so bare-version commit messages (`release: 2.3.0`) and `v`-prefixed ones (`release: v2.3.0`) both produce a bare tag and GitHub Release title

## [2.2.1] - 2026-08-04

### Changed
- `Checkbox` → `CheckboxInput`, `RadioButton` → `RadioButtonInput`, `SearchBar` → `SearchInput`, `DividerView` → `DividerLine`, `ModalView` → `ModalDialog` — cross-platform naming alignment (breaking rename)
- `ToastView`: prop `style:` → `variant:`, type `ToastStyle` → `ToastVariant` — matches Android/RN/Flutter naming (breaking rename)
- Radius scale aligned with other platforms: `UIRadius.sm` 6→4, `md` 12→8, `lg` 20→16 (visual breaking change; `xs`, `xl`, `full` unchanged)

### Added
- `ColorSwatch`: `size: CGFloat = 32` parameter lets callers override the swatch diameter/side length

### Fixed
- `ErrorStateView`: replaced magic number `.system(size: 40)` with `errorIconSize` private constant
- README: version badge color updated to `#2F6FED`; component list updated with new names

## [2.2.0] - 2026-08-04

### Added

- **Display**: `PageControl` (aka `DotIndicator`; read-only row of dots syncing with `PagerView`'s `currentPage`), `Accordion` (managed group of expandable sections mirroring `CollapsibleView`'s header/disclosure animation, single- or multi-open via `allowsMultipleOpen`), `Timeline` (aka `ActivityFeed`; connecting-line event list with `TimelineItemAlignment` for leading/trailing icon placement), `ColorSwatch` (circle/square color preview with optional label, border shown when `isSelected`)
- **Inputs**: `SearchableDropdown` (inline-filtering options list; standalone rather than a `Dropdown` wrapper since `Dropdown`'s native `Menu` backing has no seam for a custom filtered subview), `PhoneInput` (tappable flag + dial-code prefix from a 12-country default list, numeric keypad, separate formatted-display and raw-digits bindings), `CurrencyInput` (configurable prefix/suffix currency symbol, `NumberFormatter`-based locale-aware display formatting, raw `Double` value exposed separately)
- **Feedback**: `NetworkStatusBanner` (`NWPathMonitor`-backed offline banner, top- or bottom-anchored, auto-dismissing when connectivity returns, with a `manualOverride` for previews/tests), `ConfirmDialog` (+ `.confirmDialog(isPresented:title:message:...)` modifier, built on `ModalView` the same way `ActionSheet` was built on `BottomSheet`; `isDestructive` styles the confirm button with the `destructive` token)
- **Layout**: `SafeAreaWrapper` (configurable-edges safe-area API; on iOS SwiftUI is already safe-area-aware by default, so this mainly gives a consistent cross-platform-shaped API surface rather than solving a hard problem), `LabeledDivider` (two `DividerView` segments flanking a centered/leading/trailing text label)

### Fixed

- Committed a local `.swiftlint.yml` at the repo root (previously absent — a developer running `swiftlint` locally got SwiftLint's stock defaults instead of this project's actual CI ruleset, since CI fetches the shared config from `syzygy-lint-config` at runtime and the checked-in repo had never had a local copy). Local and CI now lint against an identical ruleset. `swiftlint` was not available in this environment to run and report a violation count against the new config — see the report for a manual read-through of the fetched ruleset instead.

## [2.1.0] - 2026-08-03

### Added

- **Buttons**: `LoadingButton` (built-in loading spinner state, disabled while loading), `FloatingActionButton` (circular elevated primary action button), `ButtonGroup` (segmented button row, single- or multi-select)
- **Inputs**: `TextArea` (multi-line, configurable min/max lines), `OTPInput` (auto-advancing OTP/PIN entry boxes), `TagInput` (MultiSelect text input rendering dismissible chips), `DatePickerField`, `TimePickerField` (native `DatePicker` presented via popover), `FormField` (generic label/content/error/helper wrapper), `PasswordStrengthIndicator` (length + character-class heuristic)
- **Display**: `AvatarGroup` (overlapping `Avatar` stack with "+N" overflow), `StatsCard` (aka `MetricCard`; label, value, optional trend indicator), `RatingInput` (interactive counterpart to the read-only `StarRatingView`)
- **Feedback**: `SkeletonView` (shimmering placeholder shape, rectangle or circle), `CircularProgress` (determinate ring or indeterminate spinner), `InlineAlert` (aka `Banner`; info/success/warning/error variants), `Snackbar` (bottom-anchored, auto-dismissing, consumer-composed via `.overlay(alignment: .bottom)`)
- **Overlay**: `ActionSheet` (+ `.actionSheet(isPresented:actions:)` modifier, built on `BottomSheet`), `Popover` (+ `.styledPopover(isPresented:)` convenience wrapper around the native `.popover`), `Tooltip` (+ `.tooltip(_:)` modifier, revealed via long-press)
- **Navigation**: `SideMenu` (aka `Drawer`; slide-in leading-edge panel with scrim), `FloatingTabBar` (floating + icon-and-label, filling the gap alongside edge-to-edge+labeled `TabBar` and floating+icon-only `BottomNavigationBar`), `StepIndicator` (aka `WizardSteps`), `Breadcrumbs`
- **Layout**: `AdaptiveStack` (width-based HStack/VStack switch), `FlowLayout` (wrapping row container conforming to `Layout`), `StickyHeader` (pinned header over scrolling content)
- **Transitions**: `AnyTransition.scaleTransition`, `.fadeThroughTransition` (sequential fade-out-then-fade-in)
- **Design Tokens**: `primaryMuted`, `destructiveMuted`, `successMuted`, `warningMuted`, `surfaceSecondary`, `surfaceTertiary`, `textTertiary`, `overlay`, `link`, `focus`, `separator` (Colors); `largeTitle` (Typography); `xxs`, `xxxl` (Spacing); `xs`, `xl` (Radius); `Elevation` (new file — shadow specs for `none`/`sm`/`md`/`lg`, applied via `.elevation(_:)`); `Opacity` (new file — `disabled`/`secondary`/`overlay`); `BorderWidth` (new file — `thin`/`regular`/`thick`); `IconSize` (new file — `sm`/`md`/`lg`/`xl`); `Animation` (new file — `Duration.fast/normal/slow` and `Easing.standard/decelerate/accelerate/spring(_:)`)

### Fixed

- `PagerView` moved from the Navigation category to Display — it's presentational paged content, not navigation chrome.
- CI's iOS Simulator destination pinned to `OS=26.2` (was previously unpinned, which could silently pick up whatever OS version happens to be preinstalled on the runner image and drift over time).

### Changed

- README's Design Tokens section condensed from prose descriptions to compact per-category reference tables.

## [2.0.0] - 2026-08-01

### Changed — BREAKING

- **Repository renamed and transferred**: `ios-ui-library` has moved from `github.com/aks5686/ios-ui-library` to `github.com/Syzygy-Hub/syzygy-ui-ios`.
  - Package name, product name, and target name changed from `ios-ui-library` to `syzygy-ui-ios`.
  - Module import changed from `import ios_ui_library` to `import syzygy_ui_ios`.
  - **Consumers must update their SPM package URL** to `https://github.com/Syzygy-Hub/syzygy-ui-ios` and update their import statement. No API-level renames were made to existing components — only the package/module name changed.

### Added

- **Inputs**: `SearchBar` (leading icon, clear button, built-in debounce), `ToggleSwitch`, `Checkbox`, `RadioButton`, `SliderInput`, `Dropdown`, `SegmentedControl` (inline picker for switching content in place, distinct from `TabBar`), `QuantityStepper` (+/- quantity control, named to avoid colliding with `SwiftUI.Stepper`)
- **Display**: `Avatar` (initials or image, three sizes), `DividerView`, `Chip` (with optional remove button), `ListRow` (styled tappable row wrapper), `SectionHeader`, `LazyImageView` (async image loading with a `ShimmerView` placeholder and error fallback), `CountBadge` (small numeric/dot overlay badge, distinct from `Badge`), `StarRatingView` (read-only or interactive)
- **Feedback**: `ShimmerView` (animated skeleton loader), `ProgressBar` (determinate linear progress), `PullToRefresh` (async refreshable scroll wrapper), `ErrorStateView` (retry pattern, mirrors `EmptyStateView`)
- **Overlay**: `ModalView` with a `.modal(isPresented:)` presentation modifier, `BottomSheet` with a `.bottomSheet(isPresented:)` presentation modifier, `CollapsibleView` (accordion-style expandable section)
- **Navigation**: `TabBar` (edge-to-edge, icon + label), `BottomNavigationBar` (floating icon-only pill), `AppBar` (top bar with leading/trailing accessories), `PagerView` (swipeable paged content, distinct from `TabBar`, which is navigation chrome)
- **Layout** (new category): `KeyboardAvoidingScrollView` (keyboard-avoiding scroll wrapper for forms built outside `Form`/`List`)
- **Transitions**: `AnyTransition.slideTransition(_:)` (left-to-right / right-to-left), `.crossFadeTransition`, `.slideVerticalTransition(_:)` (top-to-bottom / bottom-to-top), `.modalPresentationTransition` (slide-up + fade)

### Documentation

- Added a Syzygy banner to the top of README.md, below the badge row.
- Added a "Design Tokens" section documenting the actual `UIColorToken`, `UIFontToken`, `UISpacing`, and `UIRadius` values.
- Reordered README.md's sections to: Requirements, Installation, Components, Design Tokens, Usage, Contributing & Releases, License.
- Condensed the Usage section's code examples.

## [1.0.4] - 2024-01-01

- Fix SPM root package structure.

## [1.0.3] - 2024-01-01

- TextInput character counter, CI improvements and release docs.

## [1.0.2] - 2024-01-01

- CI-gated release workflow and usage docs.

## [1.0.1] - 2024-01-01

- Add GhostButton component.

## [1.0.0] - 2024-01-01

- Initial release.

[Unreleased]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/3.5.7...HEAD
[3.5.7]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/3.5.0...3.5.7
[3.5.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/3.0.0...3.5.0
[3.0.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.5.0...3.0.0
[2.5.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.4.0...2.5.0
[2.4.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.3.0...2.4.0
[2.3.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.2.1...2.3.0
[2.2.1]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.2.0...2.2.1
[2.2.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.1.0...2.2.0
[2.1.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/2.0.0...2.1.0
[2.0.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/1.0.4...2.0.0
[1.0.4]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/1.0.3...1.0.4
[1.0.3]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/1.0.2...1.0.3
[1.0.2]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/1.0.1...1.0.2
[1.0.1]: https://github.com/Syzygy-Hub/syzygy-ui-ios/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/Syzygy-Hub/syzygy-ui-ios/releases/tag/1.0.0
