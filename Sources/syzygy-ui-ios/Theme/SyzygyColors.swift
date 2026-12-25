import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// The semantic colours of a `SyzygyTheme`.
///
/// Every preset reads from the generated token file. To customise, copy a preset
/// and change what you need:
///
/// ```swift
/// var colors = SyzygyColors.light
/// colors.primary = .purple
/// let theme = SyzygyTheme.light.with(colors: colors)
/// ```
public struct SyzygyColors: Equatable, Sendable {
    public var primary: Color
    public var onPrimary: Color
    public var primaryMuted: Color
    public var primarySubtle: Color
    public var error: Color
    public var onError: Color
    public var errorMuted: Color
    public var destructive: Color
    public var onDestructive: Color
    public var destructiveMuted: Color
    public var success: Color
    public var onSuccess: Color
    public var successMuted: Color
    public var warning: Color
    public var onWarning: Color
    public var warningMuted: Color
    public var background: Color
    public var surface: Color
    public var surfaceSecondary: Color
    public var surfaceTertiary: Color
    public var onSurface: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var textTertiary: Color
    public var textDisabled: Color
    public var textInverse: Color
    public var border: Color
    public var separator: Color
    public var overlay: Color
    public var scrim: Color
    public var link: Color
    public var focus: Color
    public var secondary: Color
    public var disabled: Color
    public var overlayAlpha: Double

    public init(
        primary: Color, onPrimary: Color, primaryMuted: Color, primarySubtle: Color,
        error: Color, onError: Color, errorMuted: Color,
        destructive: Color, onDestructive: Color, destructiveMuted: Color,
        success: Color, onSuccess: Color, successMuted: Color,
        warning: Color, onWarning: Color, warningMuted: Color,
        background: Color, surface: Color, surfaceSecondary: Color, surfaceTertiary: Color, onSurface: Color,
        textPrimary: Color, textSecondary: Color, textTertiary: Color, textDisabled: Color, textInverse: Color,
        border: Color, separator: Color, overlay: Color, scrim: Color, link: Color, focus: Color,
        secondary: Color, disabled: Color, overlayAlpha: Double
    ) {
        self.primary = primary; self.onPrimary = onPrimary
        self.primaryMuted = primaryMuted; self.primarySubtle = primarySubtle
        self.error = error; self.onError = onError; self.errorMuted = errorMuted
        self.destructive = destructive; self.onDestructive = onDestructive
        self.destructiveMuted = destructiveMuted
        self.success = success; self.onSuccess = onSuccess; self.successMuted = successMuted
        self.warning = warning; self.onWarning = onWarning; self.warningMuted = warningMuted
        self.background = background; self.surface = surface
        self.surfaceSecondary = surfaceSecondary; self.surfaceTertiary = surfaceTertiary
        self.onSurface = onSurface
        self.textPrimary = textPrimary; self.textSecondary = textSecondary
        self.textTertiary = textTertiary; self.textDisabled = textDisabled
        self.textInverse = textInverse
        self.border = border; self.separator = separator
        self.overlay = overlay; self.scrim = scrim
        self.link = link; self.focus = focus; self.secondary = secondary; self.disabled = disabled
        self.overlayAlpha = overlayAlpha
    }
}

public extension SyzygyColors {
    /// Follows the system appearance. Components resolve it to `.light` or `.dark`.
    static let `default` = SyzygyColors(overlayAlpha: SyzygyColorTokens.Light.overlayAlpha) { pick in
        Color.adaptive(light: pick(SyzygyColorTokens.Light.self), dark: pick(SyzygyColorTokens.Dark.self))
    }

    static let light = SyzygyColors(overlayAlpha: SyzygyColorTokens.Light.overlayAlpha) { pick in
        Color(hex: pick(SyzygyColorTokens.Light.self))
    }

    static let dark = SyzygyColors(overlayAlpha: SyzygyColorTokens.Dark.overlayAlpha) { pick in
        Color(hex: pick(SyzygyColorTokens.Dark.self))
    }

    static let highContrast = SyzygyColors(overlayAlpha: SyzygyColorTokens.HighContrast.overlayAlpha) { pick in
        Color(hex: pick(SyzygyColorTokens.HighContrast.self))
    }
}

extension SyzygyColors {
    private typealias Pick = (SyzygyColorTokenSet.Type) -> UInt32

    private init(overlayAlpha: Double, _ color: (Pick) -> Color) {
        self.init(
            primary: color { $0.primary }, onPrimary: color { $0.onPrimary },
            primaryMuted: color { $0.primaryMuted }, primarySubtle: color { $0.primarySubtle },
            error: color { $0.error }, onError: color { $0.onError }, errorMuted: color { $0.errorMuted },
            destructive: color { $0.destructive }, onDestructive: color { $0.onDestructive },
            destructiveMuted: color { $0.destructiveMuted },
            success: color { $0.success }, onSuccess: color { $0.onSuccess },
            successMuted: color { $0.successMuted },
            warning: color { $0.warning }, onWarning: color { $0.onWarning },
            warningMuted: color { $0.warningMuted },
            background: color { $0.background }, surface: color { $0.surface },
            surfaceSecondary: color { $0.surfaceSecondary }, surfaceTertiary: color { $0.surfaceTertiary },
            onSurface: color { $0.onSurface },
            textPrimary: color { $0.textPrimary }, textSecondary: color { $0.textSecondary },
            textTertiary: color { $0.textTertiary }, textDisabled: color { $0.textDisabled },
            textInverse: color { $0.textInverse },
            border: color { $0.border }, separator: color { $0.separator },
            overlay: color { $0.overlay }, scrim: color { $0.scrim },
            link: color { $0.link }, focus: color { $0.focus },
            secondary: color { $0.secondary }, disabled: color { $0.disabled },
            overlayAlpha: overlayAlpha
        )
    }

    /// The colour scheme native controls should use so they match this palette.
    var colorScheme: ColorScheme {
        let resolved = background.resolve(in: EnvironmentValues())
        return 0.299 * resolved.red + 0.587 * resolved.green + 0.114 * resolved.blue < 0.5 ? .dark : .light
    }
}

// MARK: - Token sets

/// The shape shared by the three generated token enums.
protocol SyzygyColorTokenSet {
    static var primary: UInt32 { get }
    static var onPrimary: UInt32 { get }
    static var primaryMuted: UInt32 { get }
    static var primarySubtle: UInt32 { get }
    static var error: UInt32 { get }
    static var onError: UInt32 { get }
    static var errorMuted: UInt32 { get }
    static var destructive: UInt32 { get }
    static var onDestructive: UInt32 { get }
    static var destructiveMuted: UInt32 { get }
    static var success: UInt32 { get }
    static var onSuccess: UInt32 { get }
    static var successMuted: UInt32 { get }
    static var warning: UInt32 { get }
    static var onWarning: UInt32 { get }
    static var warningMuted: UInt32 { get }
    static var background: UInt32 { get }
    static var surface: UInt32 { get }
    static var surfaceSecondary: UInt32 { get }
    static var surfaceTertiary: UInt32 { get }
    static var onSurface: UInt32 { get }
    static var textPrimary: UInt32 { get }
    static var textSecondary: UInt32 { get }
    static var textTertiary: UInt32 { get }
    static var textDisabled: UInt32 { get }
    static var textInverse: UInt32 { get }
    static var border: UInt32 { get }
    static var separator: UInt32 { get }
    static var overlay: UInt32 { get }
    static var scrim: UInt32 { get }
    static var link: UInt32 { get }
    static var focus: UInt32 { get }
    static var secondary: UInt32 { get }
    static var disabled: UInt32 { get }
}

extension SyzygyColorTokens.Light: SyzygyColorTokenSet {}
extension SyzygyColorTokens.Dark: SyzygyColorTokenSet {}
extension SyzygyColorTokens.HighContrast: SyzygyColorTokenSet {}

// MARK: - Color helpers (internal to this module)

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        @Sendable func channel(_ hex: UInt32, _ shift: UInt32) -> CGFloat { CGFloat((hex >> shift) & 0xFF) / 255 }
        #if canImport(UIKit)
        return Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: channel(hex, 16), green: channel(hex, 8), blue: channel(hex, 0), alpha: 1)
        })
        #elseif canImport(AppKit)
        return Color(NSColor(name: nil) { appearance in
            let hex = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: channel(hex, 16), green: channel(hex, 8), blue: channel(hex, 0), alpha: 1)
        })
        #else
        return Color(hex: light)
        #endif
    }
}
