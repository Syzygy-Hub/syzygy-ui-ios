import SwiftUI
import SyzygyFoundation

private let errorIconSize: CGFloat = 40

/// An icon, title, subtitle, and retry action for error states.
/// Mirrors `EmptyStateView`'s structure with a destructive-tinted icon.
@MainActor
public struct ErrorStateView: View {
    @Environment(\.syzygyTheme) private var theme

    private let systemImage: String
    /// `nil` uses `strings.somethingWentWrong`.
    private let title: String?
    private let subtitle: String
    private let retryTitle: String?
    private let retryAction: (() -> Void)?

    public init(
        systemImage: String = "exclamationmark.triangle",
        title: String,
        subtitle: String,
        retryTitle: String? = nil,
        retryAction: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.retryTitle = retryTitle
        self.retryAction = retryAction
    }

    /// Shows a Foundation error: its message under "Something went wrong". The retry button
    /// appears only when the error is retryable and `retryAction` is given.
    public init(
        error: any SyzygyError,
        systemImage: String = "exclamationmark.triangle",
        retryAction: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = nil
        self.subtitle = error.message
        self.retryTitle = nil
        self.retryAction = Self.retry(for: error, action: retryAction)
    }

    static func retry(for error: any SyzygyError, action: (() -> Void)?) -> (() -> Void)? {
        error.isRetryable ? action : nil
    }

    public var body: some View {
        VStack(spacing: theme.spacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: errorIconSize))
                .foregroundStyle(theme.colors.destructive)
                .accessibilityHidden(true)

            Text(title ?? theme.strings.somethingWentWrong)
                .font(theme.typography.title)
                .foregroundStyle(theme.colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textSecondary)
                .multilineTextAlignment(.center)

            if let retryAction {
                PrimaryButton(retryTitle ?? theme.strings.retry, action: retryAction)
                    .padding(.top, theme.spacing.sm)
            }
        }
        .padding(theme.spacing.xl)
        .accessibilityElement(children: .contain)
    }
}
