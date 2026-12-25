import SwiftUI

#Preview("PrimaryButton - Light") {
    PrimaryButton("Continue") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("PrimaryButton - Dark") {
    PrimaryButton("Continue") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("SecondaryButton - Light") {
    SecondaryButton("Cancel") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SecondaryButton - Dark") {
    SecondaryButton("Cancel") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("DestructiveButton - Light") {
    DestructiveButton("Delete Account") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("DestructiveButton - Dark") {
    DestructiveButton("Delete Account") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("GhostButton - Light") {
    GhostButton("Learn More") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("GhostButton - Dark") {
    GhostButton("Learn More") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("IconButton - Light") {
    IconButton(systemImage: "heart", accessibilityLabel: "Favorite") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("IconButton - Dark") {
    IconButton(systemImage: "heart", accessibilityLabel: "Favorite") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("PrimaryButton loading - Light") {
    VStack(spacing: UISpacing.md) {
        PrimaryButton("Submit") {}
        PrimaryButton("Submit", isLoading: true) {}
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("PrimaryButton loading - Dark") {
    VStack(spacing: UISpacing.md) {
        PrimaryButton("Submit") {}
        PrimaryButton("Submit", isLoading: true) {}
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("FloatingActionButton - Light") {
    FloatingActionButton(systemName: "plus", accessibilityLabel: "Add") {}
        .padding()
        .preferredColorScheme(.light)
}

#Preview("FloatingActionButton - Dark") {
    FloatingActionButton(systemName: "plus", accessibilityLabel: "Add") {}
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("SegmentedControl buttons - Light") {
    SegmentedControl(options: ["Day", "Week", "Month"], selection: .constant("Week"), title: { $0 })
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SegmentedControl buttons - Dark") {
    SegmentedControl(options: ["Day", "Week", "Month"], selections: .constant(Set(["Week"])), title: { $0 })
        .padding()
        .preferredColorScheme(.dark)
}
