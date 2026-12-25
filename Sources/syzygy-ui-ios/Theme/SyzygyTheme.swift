import SwiftUI

/// The root theme object. Wrap with `SyzygyThemeProvider` to inject into the
/// component tree; access in any component via `@Environment(\.syzygyTheme)`.
///
/// Without a theme (or with `.default`) components follow the system light/dark
/// appearance. `.light`, `.dark` and `.highContrast` are fixed.
public struct SyzygyTheme: Equatable, Sendable {
    public var colors: SyzygyColors
    public var radius: SyzygyRadius
    public var typography: SyzygyTypography
    public var spacing: SyzygySpacing
    public var elevation: SyzygyElevation
    public var animation: SyzygyAnimation
    public var strings: SyzygyStrings

    public init(
        colors: SyzygyColors,
        radius: SyzygyRadius,
        typography: SyzygyTypography,
        spacing: SyzygySpacing,
        elevation: SyzygyElevation,
        animation: SyzygyAnimation,
        strings: SyzygyStrings = .default
    ) {
        self.colors = colors; self.radius = radius; self.typography = typography
        self.spacing = spacing; self.elevation = elevation; self.animation = animation
        self.strings = strings
    }

    /// Returns a new theme with the specified sub-objects replaced.
    public func with(
        colors: SyzygyColors? = nil,
        radius: SyzygyRadius? = nil,
        typography: SyzygyTypography? = nil,
        spacing: SyzygySpacing? = nil,
        elevation: SyzygyElevation? = nil,
        animation: SyzygyAnimation? = nil,
        strings: SyzygyStrings? = nil
    ) -> SyzygyTheme {
        SyzygyTheme(
            colors: colors ?? self.colors,
            radius: radius ?? self.radius,
            typography: typography ?? self.typography,
            spacing: spacing ?? self.spacing,
            elevation: elevation ?? self.elevation,
            animation: animation ?? self.animation,
            strings: strings ?? self.strings
        )
    }
}

public extension SyzygyTheme {
    /// Follows the system light/dark appearance.
    static let `default` = SyzygyTheme(
        colors: .default, radius: .default, typography: .default,
        spacing: .default, elevation: .default, animation: .default
    )

    /// Fixed light colours.
    static let light = SyzygyTheme(
        colors: .light, radius: .default, typography: .default,
        spacing: .default, elevation: .default, animation: .default
    )

    /// Fixed dark colours, all other tokens unchanged.
    static let dark = SyzygyTheme(
        colors: .dark, radius: .default, typography: .default,
        spacing: .default, elevation: .default, animation: .default
    )

    /// High-contrast accessibility theme.
    static let highContrast = SyzygyTheme(
        colors: .highContrast, radius: .sharp, typography: .highContrast,
        spacing: .default, elevation: .default, animation: .default
    )
}
