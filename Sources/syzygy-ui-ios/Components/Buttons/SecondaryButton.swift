import SwiftUI

/// An outlined, medium-emphasis button.
@MainActor
public struct SecondaryButton: View {
    private let title: String
    private let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .modifier(ButtonSurface(foreground: \.primary, fill: \.surface, outline: \.primary))
        }
        .buttonStyle(SurfaceButtonStyle())
        .accessibilityLabel(title)
    }
}
