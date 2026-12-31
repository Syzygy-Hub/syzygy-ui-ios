import SwiftUI
import SyzygyFoundation

/// A tappable field showing a formatted date; tapping reveals a native
/// `DatePicker` in a popover for selection.
@MainActor
public struct DatePickerField: View {
    @Environment(\.syzygyTheme) private var theme

    private let label: String
    @Binding private var date: Date
    private let text: (Date) -> String

    @State private var isPresented = false

    public init(label: String, date: Binding<Date>) {
        self.label = label
        self._date = date
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        self.text = { formatter.string(from: $0) }
    }

    /// Shows the value through your formatter in the chosen style.
    public init(
        label: String,
        date: Binding<Date>,
        formatter: any DateFormatting,
        style: SyzygyDateStyle = .medium
    ) {
        self.label = label
        self._date = date
        self.text = { formatter.format(timestamp: SyzygyTimestamp($0), style: style, now: .now()) }
    }

    var shownText: String { text(date) }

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
                    Text(shownText)
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textPrimary)
                    Spacer()
                    Image(systemName: "calendar")
                        .foregroundStyle(theme.colors.textSecondary)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, theme.spacing.sm)
                .fieldChrome()
            }
            .accessibilityLabel(label)
            .accessibilityValue(shownText)
            .popover(isPresented: $isPresented) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .accessibilityLabel(label)
                    .tint(theme.colors.primary)
                    .padding()
                    .frame(minWidth: 320)
                    .environment(\.colorScheme, theme.colors.colorScheme)
                    .presentationBackground(theme.colors.surface)
                    .presentationDetents([.medium])
            }
        }
    }
}
