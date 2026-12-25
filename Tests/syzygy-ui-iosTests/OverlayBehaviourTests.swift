import SwiftUI
import Testing
@testable import syzygy_ui_ios

@Suite("Overlays and controls")
@MainActor
struct OverlayBehaviourTests {
    @MainActor
    final class Recorder {
        var presented = true
        var log: [String] = []
        var binding: Binding<Bool> {
            Binding(get: { self.presented }, set: { self.presented = $0; self.log.append("presented \($0)") })
        }
    }

    private func dialog(_ recorder: Recorder) -> ConfirmDialogContent {
        ConfirmDialogContent(
            title: "Delete?", message: "Gone for good.", confirmLabel: nil, cancelLabel: nil,
            isDestructive: true, isPresented: recorder.binding,
            onConfirm: { recorder.log.append("confirm") }
        )
    }

    @Test func confirmClosesThenConfirms() {
        let recorder = Recorder()
        dialog(recorder).confirm()
        #expect(recorder.log == ["presented false", "confirm"])
    }

    @Test func cancelOnlyCloses() {
        let recorder = Recorder()
        dialog(recorder).cancel()
        #expect(recorder.log == ["presented false"])
    }

    @Test func snackbarActionRunsAndCloses() {
        let recorder = Recorder()
        Snackbar(
            message: "Deleted", actionLabel: "Undo",
            onAction: { recorder.log.append("undo") }, isPresented: recorder.binding
        ).performAction()
        #expect(recorder.log == ["undo", "presented false"])
    }

    @Test func accordionOpensOneOrMany() {
        #expect(Accordion.toggled(["a"], "b", allowsMultipleOpen: false) == ["b"])
        #expect(Accordion.toggled(["a"], "b", allowsMultipleOpen: true) == ["a", "b"])
        #expect(Accordion.toggled(["a"], "a", allowsMultipleOpen: false).isEmpty)
    }

    @Test func floatingTabBarReportsSelection() {
        var selected = "home"
        var reported: [String] = []
        FloatingTabBar(
            items: [TabBarItem(tag: "home", systemImage: "house", label: "Home")],
            selection: Binding(get: { selected }, set: { selected = $0 }),
            onSelectionChange: { reported.append($0) }
        ).select("search")
        #expect(selected == "search")
        #expect(reported == ["search"])
    }

    @Test func networkBannerState() {
        #expect(NetworkStatusBanner.isOffline(manualOverride: nil, isConnected: false))
        #expect(!NetworkStatusBanner.isOffline(manualOverride: nil, isConnected: true))
        #expect(NetworkStatusBanner.isOffline(manualOverride: false, isConnected: true))
        let monitor = NetworkStatusMonitor()
        monitor.update(isSatisfied: false)
        #expect(!monitor.isConnected)
    }

    @Test func progressValuesAreSafe() {
        #expect(ProgressBar.clamped(.nan) == 0)
        #expect(ProgressBar.clamped(2) == 1)
        #expect(ProgressBar.clamped(-1) == 0)
    }

    @Test func circularProgressShowsItsValue() throws {
        let quarter = try bitmap(CircularProgress(progress: 0.25)).count(SyzygyColorTokens.Light.primary)
        let full = try bitmap(CircularProgress(progress: 1)).count(SyzygyColorTokens.Light.primary)
        #expect(quarter > 0)
        #expect(full > quarter * 2)
    }

    @Test func flowLayoutRowsNeverOverlap() {
        let sizes = Array(repeating: CGSize(width: 60, height: 20), count: 5)
        let frames = FlowLayout.arrange(sizes, width: 128, spacing: 8)
        #expect(frames.map(\.minY) == [0, 0, 28, 28, 56])
        for (index, frame) in frames.enumerated() {
            #expect(frame.maxX <= 128)
            for other in frames.dropFirst(index + 1) {
                #expect(!frame.intersects(other))
            }
        }
    }

    @Test func flowLayoutReportsTheHeightItUses() throws {
        // 60 + 8 + 60 does not fit in 125, which the old sizing pass missed.
        let image = try render(
            FlowLayout(spacing: 8) {
                ForEach(0..<2, id: \.self) { _ in Color.red.frame(width: 60, height: 20) }
            },
            width: 125
        )
        #expect(image.height == 48)
    }
}
