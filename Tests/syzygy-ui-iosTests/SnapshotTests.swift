import SwiftUI
import Testing
@testable import syzygy_ui_ios

/// The main components in one picture per group, using only views that
/// `ImageRenderer` can draw (no text fields or other platform controls).
@MainActor
private enum Gallery {
    static var buttons: some View {
        VStack(spacing: 8) {
            PrimaryButton("Primary") {}
            PrimaryButton("Disabled") {}.disabled(true)
            SecondaryButton("Secondary") {}
            DestructiveButton("Destructive") {}
            GhostButton("Ghost") {}
        }
    }

    static var controls: some View {
        VStack(alignment: .leading, spacing: 8) {
            CheckboxInput(label: "Checkbox", isChecked: .constant(true))
            RadioButtonInput(label: "Radio", isSelected: true) {}
            SegmentedControl(options: ["Day", "Week"], selection: .constant("Week"), title: { $0 })
            QuantityStepper(value: .constant(3))
            StarRatingView(rating: 3)
        }
    }

    static var feedback: some View {
        VStack(spacing: 8) {
            InlineAlert(message: "Information", variant: .info)
            InlineAlert(message: "Error", variant: .error)
            ToastView(message: "Saved", variant: .success)
            Snackbar(message: "Deleted", actionLabel: "Undo", isPresented: .constant(true))
            ProgressBar(progress: 0.6)
            HStack {
                Badge("Primary", style: .primary)
                Badge("Warning", style: .warning)
                CountBadge(count: 7)
            }
        }
    }

    static var dialog: some View {
        ModalDialog {
            ConfirmDialogContent(
                title: "Delete item?", message: "This cannot be undone.",
                confirmLabel: nil, cancelLabel: nil, isDestructive: true,
                isPresented: .constant(true), onConfirm: {}
            )
        }
        .frame(height: 320)
    }

    static var navigation: some View {
        let items = [
            TabBarItem(tag: 0, systemImage: "house", label: "Home"),
            TabBarItem(tag: 1, systemImage: "person", label: "Me")
        ]
        return VStack(spacing: 8) {
            AppBar(title: "Title")
            TabBar(items: items, selection: .constant(0))
            FloatingTabBar(items: items, selection: .constant(1))
            StepIndicator(steps: ["Cart", "Pay", "Done"], currentStep: 1)
        }
    }

    static let all: [(String, AnyView)] = [
        ("buttons", AnyView(buttons)), ("controls", AnyView(controls)), ("feedback", AnyView(feedback)),
        ("dialog", AnyView(dialog)), ("navigation", AnyView(navigation))
    ]
}

@Suite("Snapshots")
@MainActor
struct SnapshotTests {
    private func picture(_ view: AnyView, _ scheme: ColorScheme) throws -> CGImage {
        let tokens: UInt32 = scheme == .dark
            ? SyzygyColorTokens.Dark.background
            : SyzygyColorTokens.Light.background
        return try render(view.padding(12).background(Color(hex: tokens)), scheme: scheme)
    }

    /// Runs everywhere: each picture draws in both appearances with that palette.
    @Test func lightAndDarkUseTheirOwnPalette() throws {
        for (name, view) in Gallery.all where name != "dialog" {
            let light = Bitmap(try picture(view, .light))
            let dark = Bitmap(try picture(view, .dark))
            #expect(light.count(SyzygyColorTokens.Light.primary) > 0 || name == "feedback", "\(name)")
            #expect(dark.count(SyzygyColorTokens.Dark.primary) > 0, "\(name)")
            #expect(light.data != dark.data, "\(name)")
        }
    }

    @Test func dialogScrimIsTranslucent() throws {
        // The corner of the dialog is scrim over white: grey, neither white nor black.
        let image = Bitmap(try render(Gallery.dialog.background(Color.white), scheme: .light))
        let corner = Int(image.data[0])
        #expect(corner > 100 && corner < 200)
    }

    #if os(iOS)
    /// Reference pictures belong to one simulator: an iPhone 17 (`iPhone18,3`) on iOS 27.0.
    /// Other models and versions draw differently.
    nonisolated static var isRecordingSimulator: Bool {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] == "iPhone18,3"
            && version.majorVersion == 27 && version.minorVersion == 0
    }

    @Test(.enabled(if: isRecordingSimulator, "Reference pictures need the iPhone 17 simulator on iOS 27.0"))
    func matchesReferencePictures() throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Snapshots")
        let recording = ProcessInfo.processInfo.environment["SYZYGY_RECORD_SNAPSHOTS"] == "1"
        for (name, view) in Gallery.all {
            for scheme in [ColorScheme.light, .dark] {
                let file = folder.appendingPathComponent("\(name)-\(scheme == .dark ? "dark" : "light").png")
                let image = try picture(view, scheme)
                if recording {
                    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                    try #require(UIImage(cgImage: image).pngData()).write(to: file)
                    continue
                }
                let reference = try #require(UIImage(contentsOfFile: file.path)?.cgImage, "missing \(name)")
                let expected = Bitmap(reference)
                let actual = Bitmap(image)
                try #require(actual.width == expected.width && actual.height == expected.height, "\(name) size")
                let different = zip(actual.data, expected.data).filter { abs(Int($0) - Int($1)) > 8 }.count
                #expect(Double(different) / Double(actual.data.count) < 0.005, "\(file.lastPathComponent)")
            }
        }
    }
    #endif
}
