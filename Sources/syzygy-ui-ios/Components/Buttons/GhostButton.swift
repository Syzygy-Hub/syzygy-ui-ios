import SwiftUI

/// A low-emphasis button with a transparent background and a primary-colored border and label.
@MainActor
public struct GhostButton: View {
    private let title: String
    private let action: () -> Void

    public init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .modifier(ButtonSurface(foreground: \.primary, fill: nil, outline: \.primary))
        }
        .buttonStyle(SurfaceButtonStyle())
        .accessibilityLabel(title)
    }
}
