import SwiftUI
import Testing
@testable import syzygy_ui_ios

private typealias Light = SyzygyColorTokens.Light
private typealias Dark = SyzygyColorTokens.Dark

/// A theme whose primary is a colour no token uses, so it can be found in pixels.
private func branded(_ base: SyzygyTheme, _ primary: UInt32) -> SyzygyTheme {
    var colors = base.colors
    colors.primary = Color(hex: primary)
    return base.with(colors: colors)
}

@Suite("Theme reaches the components")
@MainActor
struct ThemeBehaviourTests {
    @Test func everyColourComesFromTheGeneratedFile() throws {
        func check<T: SyzygyColorTokenSet>(_ colors: SyzygyColors, _ tokens: T.Type, alpha: Double) {
            let pairs: [(Color, UInt32)] = [
                (colors.primary, T.primary), (colors.onPrimary, T.onPrimary),
                (colors.primaryMuted, T.primaryMuted), (colors.primarySubtle, T.primarySubtle),
                (colors.error, T.error), (colors.onError, T.onError), (colors.errorMuted, T.errorMuted),
                (colors.destructive, T.destructive), (colors.onDestructive, T.onDestructive),
                (colors.destructiveMuted, T.destructiveMuted), (colors.success, T.success),
                (colors.onSuccess, T.onSuccess), (colors.successMuted, T.successMuted),
                (colors.warning, T.warning), (colors.onWarning, T.onWarning),
                (colors.warningMuted, T.warningMuted), (colors.background, T.background),
                (colors.surface, T.surface), (colors.surfaceSecondary, T.surfaceSecondary),
                (colors.surfaceTertiary, T.surfaceTertiary), (colors.onSurface, T.onSurface),
                (colors.textPrimary, T.textPrimary), (colors.textSecondary, T.textSecondary),
                (colors.textTertiary, T.textTertiary), (colors.textDisabled, T.textDisabled),
                (colors.textInverse, T.textInverse), (colors.border, T.border),
                (colors.separator, T.separator), (colors.overlay, T.overlay), (colors.scrim, T.scrim),
                (colors.link, T.link), (colors.focus, T.focus), (colors.secondary, T.secondary),
                (colors.disabled, T.disabled)
            ]
            #expect(pairs.count == 34)
            for (color, token) in pairs {
                #expect(hex(color) == String(format: "#%06X", token))
            }
            #expect(colors.overlayAlpha == alpha)
        }
        check(.light, Light.self, alpha: Light.overlayAlpha)
        check(.dark, Dark.self, alpha: Dark.overlayAlpha)
        check(.highContrast, SyzygyColorTokens.HighContrast.self, alpha: SyzygyColorTokens.HighContrast.overlayAlpha)
    }

    @Test func followsTheSystemWithoutATheme() throws {
        let view = PrimaryButton("Go") {}
        #expect(try bitmap(view, scheme: .light).count(Light.primary) > 500)
        #expect(try bitmap(view, scheme: .dark).count(Dark.primary) > 500)
    }

    @Test func anExplicitThemeWins() throws {
        let provider = SyzygyThemeProvider(theme: .light) { _ in PrimaryButton("Go") {} }
        #expect(try bitmap(provider, scheme: .dark).count(Light.primary) > 500)
        let subtree = PrimaryButton("Go") {}.syzygyTheme(.dark)
        #expect(try bitmap(subtree, scheme: .light).count(Dark.primary) > 500)
    }

    @Test func customLightAndDarkThemesSwitchWithTheSystem() throws {
        let provider = SyzygyThemeProvider(
            lightTheme: branded(.light, 0x00AA11),
            darkTheme: branded(.dark, 0xEE00EE)
        ) { _ in PrimaryButton("Go") {} }
        #expect(try bitmap(provider, scheme: .light).count(0x00AA11) > 500)
        #expect(try bitmap(provider, scheme: .dark).count(0xEE00EE) > 500)
    }

    @Test func aNestedProviderKeepsTheOuterCustomThemes() throws {
        let view = SyzygyThemeProvider(lightTheme: branded(.light, 0x00AA11)) { _ in
            SyzygyThemeProvider { _ in PrimaryButton("Go") {} }
        }
        #expect(try bitmap(view).count(0x00AA11) > 500)
    }

    @Test func oneExplicitThemeBeatsTheCustomPair() throws {
        let view = SyzygyThemeProvider(
            theme: branded(.light, 0x123ACB),
            lightTheme: branded(.light, 0x00AA11),
            darkTheme: branded(.dark, 0xEE00EE)
        ) { _ in PrimaryButton("Go") {} }
        #expect(try bitmap(view, scheme: .dark).count(0x123ACB) > 500)
    }

    @Test func defaultWithOtherTokensStillFollowsTheSystem() {
        let pair = SyzygySystemThemes(light: branded(.light, 0x00AA11), dark: branded(.dark, 0xEE00EE))
        let theme = SyzygyTheme.default.with(radius: .sharp)
        let dark = pair.resolve(theme, for: .dark)
        #expect(dark.radius == .sharp)
        #expect(hex(dark.colors.primary) == "#EE00EE")
        #expect(dark.colors.overlayAlpha == Dark.overlayAlpha)
        #expect(pair.resolve(.highContrast, for: .dark) == .highContrast)
    }

    @Test func componentsUseTheProvidedPrimary() throws {
        let theme = branded(.light, 0xEE00EE)
        let items = [TabBarItem(tag: 0, systemImage: "house", label: "Home")]
        let views: [(String, AnyView)] = [
            ("secondary", AnyView(SecondaryButton("A") {})),
            ("ghost", AnyView(GhostButton("A") {})),
            ("fab", AnyView(FloatingActionButton(systemName: "plus", accessibilityLabel: "Add") {})),
            ("segmented", AnyView(SegmentedControl(options: ["A"], selection: .constant("A"), title: { $0 }))),
            ("checkbox", AnyView(CheckboxInput(label: "A", isChecked: .constant(true)))),
            ("radio", AnyView(RadioButtonInput(label: "A", isSelected: true) {})),
            ("progress", AnyView(ProgressBar(progress: 1))),
            ("circular", AnyView(CircularProgress(progress: 1))),
            ("pageControl", AnyView(PageControl(pageCount: 2, currentPage: 0))),
            ("badge", AnyView(Badge("A", style: .primary))),
            ("avatar", AnyView(Avatar(initials: "AB"))),
            ("tabBar", AnyView(TabBar(items: items, selection: .constant(0)))),
            ("floatingTabBar", AnyView(FloatingTabBar(items: items, selection: .constant(0)))),
            ("back", AnyView(BackButton {})),
            ("steps", AnyView(StepIndicator(steps: ["A", "B"], currentStep: 1))),
            ("timeline", AnyView(Timeline(items: [TimelineItem(title: "A")])))
        ]
        for (name, view) in views {
            #expect(try bitmap(view.syzygyTheme(theme)).count(0xEE00EE) > 0, "\(name)")
        }
    }

    @Test func builtInTextCanBeReplaced() throws {
        var strings = SyzygyStrings.default
        #expect(strings.retry == "Retry")
        strings.back = "Zurück zur Übersicht"
        let english = try render(BackButton {}.fixedSize())
        let german = try render(BackButton {}.fixedSize().syzygyTheme(.default.with(strings: strings)))
        #expect(Bitmap(german).count(Light.primary) > Bitmap(english).count(Light.primary))
        #expect(strings.format(strings.step, ["index": 2, "count": 3]) == "Step 2 of 3")
    }

    @Test func disabledButtonsUseReadableColoursUndimmed() throws {
        for scheme in [ColorScheme.light, .dark] {
            let image = try bitmap(PrimaryButton("Disabled") {}.disabled(true), scheme: scheme)
            #expect(image.count(scheme == .dark ? Dark.disabled : Light.disabled) > 500)
            #expect(image.count(scheme == .dark ? Dark.textSecondary : Light.textSecondary) > 20)
        }
    }

    @Test func versionMatchesTheRelease() {
        #expect(SyzygyUI.version == "3.5.0")
    }
}
