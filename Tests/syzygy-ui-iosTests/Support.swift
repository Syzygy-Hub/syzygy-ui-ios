import SwiftUI
import Testing
@testable import syzygy_ui_ios

#if canImport(UIKit)
import UIKit
#endif

/// A rendered view as sRGB pixels.
struct Bitmap {
    let width: Int
    let height: Int
    let data: [UInt8]

    init(_ image: CGImage) {
        width = image.width
        height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height,
                bitsPerComponent: 8, bytesPerRow: image.width * 4, space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        data = bytes
    }

    /// How many opaque pixels are within a small distance of `hex`.
    func count(_ hex: UInt32) -> Int {
        let target = [Int((hex >> 16) & 0xFF), Int((hex >> 8) & 0xFF), Int(hex & 0xFF)]
        var found = 0
        for index in stride(from: 0, to: data.count, by: 4) where data[index + 3] > 250 {
            if (0..<3).allSatisfy({ abs(Int(data[index + $0]) - target[$0]) <= 3 }) { found += 1 }
        }
        return found
    }

    /// The first column with a pixel that `matches`, in some rows or in all.
    func leftEdge(rows: Range<Int>? = nil, _ matches: ([UInt8]) -> Bool) -> Int? {
        (0..<width).first { column in
            (rows ?? 0..<height).contains { row in
                let start = (row * width + column) * 4
                return matches(Array(data[start..<start + 4]))
            }
        }
    }

    /// Where each line of text in the colour `hex` starts, from the top. Lines are apart by empty rows.
    func lineStarts(_ hex: UInt32) -> [Int] {
        let target = [Int((hex >> 16) & 0xFF), Int((hex >> 8) & 0xFF), Int(hex & 0xFF)]
        // Close to the colour is enough, because thin letters are blended with what is behind them.
        let isText = { (pixel: [UInt8]) in (0..<3).allSatisfy { abs(Int(pixel[$0]) - target[$0]) < 50 } }
        var starts: [Int] = []
        var top: Int?
        for row in 0...height {
            if row < height, leftEdge(rows: row..<row + 1, isText) != nil {
                top = top ?? row
            } else if let first = top {
                if let edge = leftEdge(rows: first..<row, isText) { starts.append(edge) }
                top = nil
            }
        }
        return starts
    }
}

/// Waits for work scheduled on the main actor, however busy the machine is.
@MainActor
func eventually(_ condition: () -> Bool) async {
    for _ in 0..<600 where !condition() {
        try? await Task.sleep(nanoseconds: 100_000_000)
    }
}

@MainActor
func render<V: View>(_ view: V, scheme: ColorScheme = .light, width: CGFloat = 320) throws -> CGImage {
    let renderer = ImageRenderer(content: view.frame(width: width).environment(\.colorScheme, scheme))
    renderer.scale = 1
    return try #require(renderer.cgImage)
}

@MainActor
func bitmap<V: View>(_ view: V, scheme: ColorScheme = .light) throws -> Bitmap {
    Bitmap(try render(view, scheme: scheme))
}

@MainActor
func hex(_ color: Color) -> String {
    let resolved = color.resolve(in: EnvironmentValues())
    func byte(_ component: Float) -> Int { Int((component * 255).rounded()) }
    return String(format: "#%02X%02X%02X", byte(resolved.red), byte(resolved.green), byte(resolved.blue))
}

#if os(iOS)
/// Puts a view on screen so its real UIKit controls can be driven.
@MainActor
final class Host {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 700))
    let controller: UIViewController

    init<V: View>(_ view: V) {
        controller = UIHostingController(rootView: view)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
    }

    func settle() async {
        try? await Task.sleep(nanoseconds: 150_000_000)
    }

    func textField() throws -> UITextField {
        func find(_ view: UIView) -> UITextField? {
            if let field = view as? UITextField { return field }
            return view.subviews.lazy.compactMap(find).first
        }
        return try #require(find(window))
    }

    /// Changes the field's text and fires its editing-changed action, which is
    /// what a keystroke or paste does. A test bundle has no app to host a
    /// keyboard, so `insertText` does nothing here.
    func setText(_ text: String) async throws {
        let field = try textField()
        field.text = text
        for target in field.allTargets {
            for action in field.actions(forTarget: target, forControlEvent: .editingChanged) ?? [] {
                _ = (target.base as AnyObject).perform(NSSelectorFromString(action), with: field)
            }
        }
        await settle()
    }

    /// Adds one character at a time to whatever the field shows.
    func type(_ text: String) async throws {
        for character in text {
            try await setText((try textField().text ?? "") + String(character))
        }
    }

    func deleteBackward(_ times: Int = 1) async throws {
        for _ in 0..<times {
            try await setText(String((try textField().text ?? "").dropLast()))
        }
    }
}

/// A value a hosted view can bind to and a test can read and change.
@MainActor
@Observable
final class Box<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

struct Bound<Value, Content: View>: View {
    @Bindable var box: Box<Value>
    let content: (Binding<Value>) -> Content
    var body: some View { content($box.value) }
}
#endif
