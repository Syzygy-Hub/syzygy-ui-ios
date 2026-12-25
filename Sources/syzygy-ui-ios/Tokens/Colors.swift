import SwiftUI

/// Static colour tokens that follow the system appearance.
///
/// These are the values of `SyzygyColors.default`. They do not follow a theme you
/// provide; inside views, prefer `@Environment(\.syzygyTheme)`.
public enum UIColorToken {
    // MARK: - Brand
    public static let primary = SyzygyColors.default.primary
    public static let onPrimary = SyzygyColors.default.onPrimary
    public static let primaryMuted = SyzygyColors.default.primaryMuted
    public static let primarySubtle = SyzygyColors.default.primarySubtle

    // MARK: - Status
    public static let error = SyzygyColors.default.error
    public static let onError = SyzygyColors.default.onError
    public static let errorMuted = SyzygyColors.default.errorMuted
    public static let destructive = SyzygyColors.default.destructive
    public static let onDestructive = SyzygyColors.default.onDestructive
    public static let destructiveMuted = SyzygyColors.default.destructiveMuted
    public static let success = SyzygyColors.default.success
    public static let onSuccess = SyzygyColors.default.onSuccess
    public static let successMuted = SyzygyColors.default.successMuted
    public static let warning = SyzygyColors.default.warning
    public static let onWarning = SyzygyColors.default.onWarning
    public static let warningMuted = SyzygyColors.default.warningMuted

    // MARK: - Surface
    public static let background = SyzygyColors.default.background
    public static let surface = SyzygyColors.default.surface
    public static let surfaceSecondary = SyzygyColors.default.surfaceSecondary
    public static let surfaceTertiary = SyzygyColors.default.surfaceTertiary
    public static let onSurface = SyzygyColors.default.onSurface

    // MARK: - Text
    public static let textPrimary = SyzygyColors.default.textPrimary
    public static let textSecondary = SyzygyColors.default.textSecondary
    public static let textTertiary = SyzygyColors.default.textTertiary
    public static let textDisabled = SyzygyColors.default.textDisabled
    public static let textInverse = SyzygyColors.default.textInverse

    // MARK: - UI
    public static let border = SyzygyColors.default.border
    public static let separator = SyzygyColors.default.separator
    /// Base colour behind modals. Apply `.opacity()`.
    public static let overlay = SyzygyColors.default.overlay
    public static let scrim = SyzygyColors.default.scrim
    public static let link = SyzygyColors.default.link
    public static let focus = SyzygyColors.default.focus
    public static let secondary = SyzygyColors.default.secondary
    public static let disabled = SyzygyColors.default.disabled
}
