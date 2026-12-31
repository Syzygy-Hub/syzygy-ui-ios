import SwiftUI
import Testing
@testable import syzygy_ui_ios

/// How components lay themselves out: at large text sizes, in little space and with long titles.
@Suite("Layout")
@MainActor
struct LayoutBehaviourTests {
    private typealias Light = SyzygyColorTokens.Light
    private typealias Dark = SyzygyColorTokens.Dark

    private let steps = ["Cart", "Shipping", "Payment", "Review"]

    private func height<V: View>(_ view: V, width: CGFloat = 320, textSize: DynamicTypeSize = .large) throws -> Int {
        try render(view.dynamicTypeSize(textSize), width: width).height
    }

    @Test func comingStepsAreVisible() throws {
        // Two coming steps: two dots of 8 points across.
        let view = StepIndicator(steps: ["A", "B", "C"], currentStep: 0)
        #expect(try bitmap(view.background(Color(hex: Light.surface))).count(Light.textTertiary) > 40)
        #expect(try bitmap(view.background(Color(hex: Dark.surface)), scheme: .dark).count(Dark.textTertiary) > 40)
    }

    @Test func stepsAreBelowEachOtherAtAccessibilitySizes() throws {
        let view = StepIndicator(steps: steps, currentStep: 1)
        #expect(try height(view, textSize: .xLarge) < 80)
        // One indicator of 24 points for each step, and the lines between them.
        #expect(try height(view, textSize: .accessibility1) > 4 * 24 + 3 * 8)
    }

    @Test func stepLabelsStayWholeAtLargeSizes() throws {
        let short = StepIndicator(steps: ["A", "B", "C", "D"], currentStep: 1)
        #expect(try height(StepIndicator(steps: steps, currentStep: 1), width: 360, textSize: .xxxLarge)
            == height(short, width: 360, textSize: .xxxLarge))
    }

    @Test func segmentsAreBelowEachOtherAtAccessibilitySizes() throws {
        let view = SegmentedControl(
            options: ["Loading", "Loaded", "Empty"], selection: .constant("Empty"), title: { $0 }
        )
        #expect(try height(view, textSize: .xLarge) < 2 * 44)
        #expect(try height(view, textSize: .accessibility1) >= 3 * 44)
    }

    @Test func adaptiveStackIsAsTallAsItsContent() throws {
        let stack = AdaptiveStack(breakpoint: 500, spacing: 10) {
            Color.red.frame(width: 50, height: 40)
            Color.blue.frame(width: 50, height: 40)
        }
        #expect(try height(stack, width: 499) == 90)
        #expect(try height(stack, width: 500) == 40)
        // It fills the width, with its content in the middle.
        let image = Bitmap(try render(stack, width: 200))
        #expect(image.width == 200)
        #expect(image.leftEdge { $0[0] > 200 && $0[2] < 100 } == 75)
    }

    #if os(iOS)
    // The macOS button style keeps a title on one line.
    @Test func wrappedTitlesStartAtTheSameEdge() throws {
        // Capitals of one height, so that lines never touch.
        let title = "HHHHHH HHHHHH HHHHHH HHHHHH HHHHHH HH"
        let views: [(String, AnyView)] = [
            ("checkbox", AnyView(CheckboxInput(label: title, isChecked: .constant(true)))),
            ("radio", AnyView(RadioButtonInput(label: title, isSelected: true) {})),
            ("accordion", AnyView(Accordion(sections: [AccordionSection(id: "a", title: title) { EmptyView() }])))
        ]
        for (name, view) in views {
            let filled = view.frame(maxWidth: .infinity).background(Color.white)
            let edges = Bitmap(try render(filled, width: 200)).lineStarts(Light.textPrimary)
            #expect(edges.count > 1, "\(name)")
            #expect((edges.max() ?? 0) - (edges.min() ?? 0) <= 4, "\(name): \(edges)")
        }
    }
    #endif
}
