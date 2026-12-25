import SwiftUI

/// A `ScrollView` for forms built outside `Form`/`List`. SwiftUI already keeps
/// scroll content above the keyboard, so this adds no inset of its own; dragging
/// the content dismisses the keyboard.
@MainActor
public struct KeyboardAvoidingScrollView<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            content
        }
        .scrollDismissesKeyboard(.interactively)
    }
}
