import SwiftUI

/// A bottom-anchored temporary message view with an optional action button,
/// auto-dismissing after `duration`. Consumers conditionally show this
/// themselves (e.g. via `.overlay(alignment: .bottom)`) rather than relying
/// on a global overlay-manager singleton, matching this library's
/// no-hidden-global-state pattern.
@MainActor
public struct Snackbar: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let message: String
    private let actionLabel: String?
    private let onAction: (() -> Void)?
    @Binding private var isPresented: Bool
    private let duration: TimeInterval

    public init(
        message: String,
        actionLabel: String? = nil,
        onAction: (() -> Void)? = nil,
        isPresented: Binding<Bool>,
        duration: TimeInterval = 3.0
    ) {
        self.message = message
        self.actionLabel = actionLabel
        self.onAction = onAction
        self._isPresented = isPresented
        self.duration = duration
    }

    func performAction() {
        onAction?()
        isPresented = false
    }

    public var body: some View {
        Group {
            if isPresented {
                HStack(spacing: theme.spacing.md) {
                    Text(message)
                        .font(theme.typography.subheadline)
                        .foregroundStyle(theme.colors.textInverse)

                    Spacer()

                    if let actionLabel {
                        Button(action: performAction) {
                            Text(actionLabel)
                                .font(theme.typography.subheadline.weight(.bold))
                                .underline()
                                .foregroundStyle(theme.colors.textInverse)
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                    }
                }
                .padding(.horizontal, theme.spacing.md)
                .padding(.vertical, theme.spacing.xs)
                .frame(minHeight: 44)
                .background(theme.colors.textPrimary)
                .clipShape(RoundedRectangle(cornerRadius: theme.radius.md))
                .padding(.horizontal, theme.spacing.md)
                .padding(.bottom, theme.spacing.md)
                .transition(reduceMotion ? .identity : .move(edge: .bottom).combined(with: .opacity))
                .task(id: message) {
                    AccessibilityNotification.Announcement(message).post()
                    try? await Task.sleep(nanoseconds: UInt64(max(duration, 0) * 1_000_000_000))
                    if !Task.isCancelled {
                        isPresented = false
                    }
                }
                .accessibilityElement(children: .contain)
            }
        }
        .animation(reduceMotion ? nil : theme.animation.standard(), value: isPresented)
    }
}
