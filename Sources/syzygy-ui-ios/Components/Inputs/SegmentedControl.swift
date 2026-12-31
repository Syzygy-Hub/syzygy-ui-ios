import SwiftUI

/// An inline, single-row segmented control for a small set of options. Selects
/// one option, or several with the `selections:` initialiser. At accessibility
/// text sizes the options are below each other, so that no word is broken.
@MainActor
public struct SegmentedControl<Option: Hashable>: View {
    @Environment(\.syzygyTheme) private var theme
    @Environment(\.dynamicTypeSize) private var textSize

    private let options: [Option]
    private let multiSelect: Bool
    @Binding private var selection: Set<Option>
    private let title: (Option) -> String

    public init(options: [Option], selection: Binding<Option>, title: @escaping (Option) -> String) {
        self.options = options
        self.multiSelect = false
        self._selection = Binding(
            get: { [selection.wrappedValue] },
            set: { newValue in
                if let first = newValue.first { selection.wrappedValue = first }
            }
        )
        self.title = title
    }

    public init(options: [Option], selections: Binding<Set<Option>>, title: @escaping (Option) -> String) {
        self.options = options
        self.multiSelect = true
        self._selection = selections
        self.title = title
    }

    public var body: some View {
        let layout = textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))
        layout {
            ForEach(options, id: \.self) { option in
                let isSelected = selection.contains(option)
                Button {
                    selection = Self.toggled(selection, option, multiSelect: multiSelect)
                } label: {
                    Text(title(option))
                        .font(theme.typography.subheadline)
                        .foregroundStyle(isSelected ? theme.colors.onPrimary : theme.colors.textPrimary)
                        .padding(.horizontal, theme.spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isSelected ? theme.colors.primary : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: theme.radius.sm))
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(title(option))
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(theme.spacing.xxs)
        .background(theme.colors.surface)
        .overlay(
            RoundedRectangle(cornerRadius: theme.radius.md)
                .stroke(theme.colors.border, lineWidth: UIBorderWidth.regular)
        )
        .clipShape(RoundedRectangle(cornerRadius: theme.radius.md))
    }

    static func toggled(_ selection: Set<Option>, _ option: Option, multiSelect: Bool) -> Set<Option> {
        multiSelect ? selection.symmetricDifference([option]) : [option]
    }
}
