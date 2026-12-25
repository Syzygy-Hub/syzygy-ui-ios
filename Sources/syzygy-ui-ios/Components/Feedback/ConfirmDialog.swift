import SwiftUI

/// The body of `.confirmDialog(isPresented:)`, shown in a `ModalDialog`.
@MainActor
struct ConfirmDialogContent: View {
    @Environment(\.syzygyTheme) private var theme

    let title: String
    let message: String
    let confirmLabel: String?
    let cancelLabel: String?
    let isDestructive: Bool
    @Binding var isPresented: Bool
    let onConfirm: () -> Void

    func confirm() {
        isPresented = false
        onConfirm()
    }

    func cancel() {
        isPresented = false
    }

    var body: some View {
        VStack(spacing: theme.spacing.md) {
            Text(title)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text(message)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .multilineTextAlignment(.center)

            HStack(spacing: theme.spacing.sm) {
                Button(role: .cancel, action: cancel) {
                    Text(cancelLabel ?? theme.strings.cancel)
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }

                Button(role: isDestructive ? .destructive : nil, action: confirm) {
                    Text(confirmLabel ?? theme.strings.confirm)
                        .font(theme.typography.body.weight(.semibold))
                        .foregroundStyle(isDestructive ? theme.colors.destructive : theme.colors.primary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
            }
        }
    }
}

/// Presents a confirm/cancel dialog when `isPresented` is true. Button labels
/// default to the theme's strings.
public extension View {
    @MainActor
    func confirmDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        confirmLabel: String? = nil,
        cancelLabel: String? = nil,
        isDestructive: Bool = false,
        onConfirm: @escaping () -> Void
    ) -> some View {
        self.modal(isPresented: isPresented) {
            ConfirmDialogContent(
                title: title,
                message: message,
                confirmLabel: confirmLabel,
                cancelLabel: cancelLabel,
                isDestructive: isDestructive,
                isPresented: isPresented,
                onConfirm: onConfirm
            )
        }
    }
}
