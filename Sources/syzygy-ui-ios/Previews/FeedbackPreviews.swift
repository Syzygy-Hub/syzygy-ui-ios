import SwiftUI

#Preview("LoadingView - Light") {
    LoadingView(message: "Loading...")
        .preferredColorScheme(.light)
}

#Preview("LoadingView - Dark") {
    LoadingView(message: "Loading...")
        .preferredColorScheme(.dark)
}

#Preview("EmptyStateView - Light") {
    EmptyStateView(
        systemImage: "tray",
        title: "No Items",
        subtitle: "You don't have any items yet.",
        ctaTitle: "Add Item",
        ctaAction: {}
    )
    .preferredColorScheme(.light)
}

#Preview("EmptyStateView - Dark") {
    EmptyStateView(
        systemImage: "tray",
        title: "No Items",
        subtitle: "You don't have any items yet.",
        ctaTitle: "Add Item",
        ctaAction: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("ToastView - Light") {
    VStack(spacing: UISpacing.md) {
        ToastView(message: "Saved successfully", variant: .success)
        ToastView(message: "Check your connection", variant: .warning)
        ToastView(message: "Something went wrong", variant: .error)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("ToastView - Dark") {
    VStack(spacing: UISpacing.md) {
        ToastView(message: "Saved successfully", variant: .success)
        ToastView(message: "Check your connection", variant: .warning)
        ToastView(message: "Something went wrong", variant: .error)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("SkeletonView fill - Light") {
    VStack(spacing: UISpacing.sm) {
        SkeletonView(height: nil)
            .frame(height: 16)
        SkeletonView(height: nil)
            .frame(height: 16)
            .frame(maxWidth: 200)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("SkeletonView fill - Dark") {
    VStack(spacing: UISpacing.sm) {
        SkeletonView(height: nil)
            .frame(height: 16)
        SkeletonView(height: nil)
            .frame(height: 16)
            .frame(maxWidth: 200)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("ProgressBar - Light") {
    ProgressBar(progress: 0.65)
        .padding()
        .preferredColorScheme(.light)
}

#Preview("ProgressBar - Dark") {
    ProgressBar(progress: 0.65)
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("PullToRefresh - Light") {
    PullToRefresh(
        onRefresh: {},
        content: {
            VStack(spacing: UISpacing.sm) {
                ForEach(0..<5, id: \.self) { index in
                    Text("Row \(index)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
            }
        }
    )
    .preferredColorScheme(.light)
}

#Preview("PullToRefresh - Dark") {
    PullToRefresh(
        onRefresh: {},
        content: {
            VStack(spacing: UISpacing.sm) {
                ForEach(0..<5, id: \.self) { index in
                    Text("Row \(index)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
            }
        }
    )
    .preferredColorScheme(.dark)
}

#Preview("ErrorStateView - Light") {
    ErrorStateView(
        title: "Something went wrong",
        subtitle: "We couldn't load this page.",
        retryAction: {}
    )
    .preferredColorScheme(.light)
}

#Preview("ErrorStateView - Dark") {
    ErrorStateView(
        title: "Something went wrong",
        subtitle: "We couldn't load this page.",
        retryAction: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("SkeletonView - Light") {
    VStack(spacing: UISpacing.sm) {
        SkeletonView(shape: .rectangle(), width: 200, height: 16)
        SkeletonView(shape: .circle, width: 48, height: 48)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("SkeletonView - Dark") {
    VStack(spacing: UISpacing.sm) {
        SkeletonView(shape: .rectangle(), width: 200, height: 16)
        SkeletonView(shape: .circle, width: 48, height: 48)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("CircularProgress - Light") {
    HStack(spacing: UISpacing.lg) {
        CircularProgress(progress: 0.65)
        CircularProgress(progress: nil)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("CircularProgress - Dark") {
    HStack(spacing: UISpacing.lg) {
        CircularProgress(progress: 0.65)
        CircularProgress(progress: nil)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("InlineAlert - Light") {
    VStack(spacing: UISpacing.sm) {
        InlineAlert(message: "New version available", variant: .info)
        InlineAlert(message: "Changes saved", variant: .success)
        InlineAlert(message: "Storage almost full", variant: .warning)
        InlineAlert(message: "Failed to sync", variant: .error)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("InlineAlert - Dark") {
    VStack(spacing: UISpacing.sm) {
        InlineAlert(message: "New version available", variant: .info)
        InlineAlert(message: "Changes saved", variant: .success)
        InlineAlert(message: "Storage almost full", variant: .warning)
        InlineAlert(message: "Failed to sync", variant: .error)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Snackbar - Light") {
    ZStack(alignment: .bottom) {
        Color.clear
        Snackbar(message: "Item deleted", actionLabel: "Undo", onAction: {}, isPresented: .constant(true))
    }
    .preferredColorScheme(.light)
}

#Preview("Snackbar - Dark") {
    ZStack(alignment: .bottom) {
        Color.clear
        Snackbar(message: "Item deleted", actionLabel: "Undo", onAction: {}, isPresented: .constant(true))
    }
    .preferredColorScheme(.dark)
}

#Preview("NetworkStatusBanner - Light") {
    NetworkStatusBanner(alignment: .top, manualOverride: false)
        .preferredColorScheme(.light)
}

#Preview("NetworkStatusBanner - Dark") {
    NetworkStatusBanner(alignment: .bottom, manualOverride: false)
        .preferredColorScheme(.dark)
}

#Preview("ConfirmDialog - Light") {
    Color.clear
        .confirmDialog(
            isPresented: .constant(true),
            title: "Delete item?",
            message: "This action cannot be undone.",
            isDestructive: true,
            onConfirm: {}
        )
        .preferredColorScheme(.light)
}

#Preview("ConfirmDialog - Dark") {
    Color.clear
        .confirmDialog(
            isPresented: .constant(true),
            title: "Delete item?",
            message: "This action cannot be undone.",
            isDestructive: true,
            onConfirm: {}
        )
        .preferredColorScheme(.dark)
}
