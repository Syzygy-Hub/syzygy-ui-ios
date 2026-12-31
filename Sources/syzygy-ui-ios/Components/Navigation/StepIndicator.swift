import SwiftUI

/// A horizontal step-progress indicator (also known as "WizardSteps"),
/// showing completed / active / pending states connected by lines. At accessibility
/// text sizes the steps are below each other, so that no label is broken.
@MainActor
public struct StepIndicator: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.dynamicTypeSize) private var textSize

    private let steps: [String]
    private let currentStep: Int

    public init(steps: [String], currentStep: Int) {
        self.steps = steps
        self.currentStep = currentStep
    }

    public var body: some View {
        Group {
            if textSize.isAccessibilitySize { column } else { row }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.strings.format(
            theme.strings.step, ["index": currentStep + 1, "count": steps.count]
        ))
        .accessibilityValue(steps.indices.contains(currentStep) ? steps[currentStep] : "")
    }

    private var row: some View {
        HStack(spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, label in
                VStack(spacing: theme.spacing.xs) {
                    indicator(for: index)
                    text(label, for: index)
                        .multilineTextAlignment(.center)
                }
                // The labels get their width first, and the lines share the rest.
                .layoutPriority(1)

                if index < steps.count - 1 {
                    line(after: index)
                        .frame(minWidth: theme.spacing.xs)
                        .frame(height: UIBorderWidth.thick)
                        .offset(y: -14)
                }
            }
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, label in
                HStack(spacing: theme.spacing.sm) {
                    indicator(for: index)
                    text(label, for: index)
                }

                if index < steps.count - 1 {
                    line(after: index)
                        .frame(width: UIBorderWidth.thick, height: theme.spacing.md)
                        // Under the middle of the indicator.
                        .frame(width: 24)
                }
            }
        }
    }

    private func text(_ label: String, for index: Int) -> some View {
        Text(label)
            .font(theme.typography.caption)
            .foregroundStyle(index == currentStep ? theme.colors.textPrimary : theme.colors.textSecondary)
    }

    private func line(after index: Int) -> some View {
        Rectangle()
            .fill(index < currentStep ? theme.colors.primary : theme.colors.border)
    }

    @ViewBuilder
    private func indicator(for index: Int) -> some View {
        if index < currentStep {
            Circle()
                .fill(theme.colors.primary)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.caption2)
                        .foregroundStyle(theme.colors.onPrimary)
                )
                .frame(width: 24, height: 24)
        } else if index == currentStep {
            Circle()
                .stroke(theme.colors.primary, lineWidth: UIBorderWidth.thick)
                .background(Circle().fill(theme.colors.surface))
                .frame(width: 24, height: 24)
        } else {
            Circle()
                .fill(theme.colors.textTertiary)
                .frame(width: 8, height: 8)
                .frame(width: 24, height: 24)
        }
    }
}
