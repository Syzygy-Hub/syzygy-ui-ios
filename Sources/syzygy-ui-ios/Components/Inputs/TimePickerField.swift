import SwiftUI

/// A tappable field showing a formatted time; tapping reveals a native
/// `DatePicker` (hour/minute) in a popover for selection.
@MainActor
public struct TimePickerField: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    @Binding private var time: Date
    private let formatter: DateFormatter

    @State private var isPresented = false

    public init(label: String, time: Binding<Date>) {
        self.label = label
        self._time = time
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        self.formatter = formatter
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(label)
                .font(theme.typography.subheadline)
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)

            Button {
                isPresented = true
            } label: {
                HStack {
                    Text(formatter.string(from: time))
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textPrimary)
                    Spacer()
                    Image(systemName: "clock")
                        .foregroundStyle(theme.colors.textSecondary)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, theme.spacing.sm)
                .fieldChrome()
            }
            .accessibilityLabel(label)
            .accessibilityValue(formatter.string(from: time))
            .popover(isPresented: $isPresented) {
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    #if os(iOS)
                    .datePickerStyle(.wheel)
                    #endif
                    .labelsHidden()
                    .accessibilityLabel(label)
                    .padding()
                    .environment(\.colorScheme, theme.colors.colorScheme)
                    .presentationBackground(theme.colors.surface)
                    .presentationDetents([.medium])
            }
        }
    }
}
