import Combine
import SwiftUI
import SyzygyFoundation
import SyzygyFoundationTesting
import Testing
@testable import syzygy_ui_ios

struct FakeError: SyzygyError {
    var code: SyzygyErrorCode = .timeout
    var message = "The server took too long."
    var severity: SyzygyErrorSeverity { .error }
    var underlyingError: (any Error)? { nil }
}

private struct Rule: ValidationRule {
    let message: String
    let passes: @Sendable (String) -> Bool

    func validate(_ value: String) -> ValidationResult {
        passes(value) ? .valid : .invalid(messages: [message])
    }
}

private final class CountingProvider: ConnectivityProvider, @unchecked Sendable {
    let base = MockConnectivityProvider()
    var disposals = 0
    var state: ConnectivityState { base.state }
    var statePublisher: AnyPublisher<ConnectivityState, Never> { base.statePublisher }
    var isConnected: Bool { base.isConnected }
    func dispose() { disposals += 1 }
}

@Suite("Forms")
@MainActor
struct FormTests {
    private let rules: [any ValidationRule<String>] = [
        Rule(message: "Required") { !$0.isEmpty },
        Rule(message: "Too short") { $0.count >= 3 }
    ]

    @Test func helperReturnsEveryMessage() {
        #expect(FormValidation.messages(for: "", rules: rules) == ["Required", "Too short"])
        #expect(FormValidation.messages(for: "ab", rules: rules) == ["Too short"])
        #expect(FormValidation.messages(for: "abc", rules: rules).isEmpty)
    }

    @Test func firstMessageAppearsAfterAChangeOrOnSubmit() {
        func shown(_ explicit: String?, changed: Bool, submit: Bool) -> String? {
            FormValidation.visibleMessage(
                explicit: explicit, ruleMessages: ["Required", "Too short"],
                hasChanged: changed, showErrors: submit
            )
        }
        #expect(shown(nil, changed: false, submit: false) == nil)
        #expect(shown(nil, changed: true, submit: false) == "Required")
        #expect(shown(nil, changed: false, submit: true) == "Required")
        #expect(shown("Taken", changed: false, submit: false) == "Taken")
        #expect(shown("Taken", changed: true, submit: true) == "Taken")
        #expect(shown("", changed: false, submit: false) == nil)
        #expect(shown("", changed: false, submit: true) == "Required")
    }

    @Test func erasedValuesCompare() {
        #expect(FieldValue("a") == FieldValue("a"))
        #expect(FieldValue("a") != FieldValue("b"))
        #expect(FieldValue(1) != FieldValue("1"))
    }

    #if os(iOS)
    /// The field grows by the message line, so its height shows whether a message is up.
    @Test func theFieldShowsTheMessageOnceTheValueChanges() async {
        let box = Box("")
        let height = Box(CGFloat.zero)
        let host = Host(Bound(box: box) { value in
            FormField(label: "Name", value: value.wrappedValue, rules: rules) { Text("field") }
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { height.value = $0 }
        })
        await host.settle()
        let before = height.value
        #expect(before > 0)
        box.value = "a"
        await eventually { height.value > before }
        #expect(height.value > before)
    }
    #endif

    @Test func showErrorsShowsTheMessageAtOnce() throws {
        func field(_ submit: Bool) -> some View {
            FormField(label: "Name", value: "", rules: rules, showErrors: submit) { Text("field") }
        }
        #expect(try render(field(true)).height > render(field(false)).height)
    }
}

@Suite("Screens from Foundation state")
@MainActor
struct ScreenStateTests {
    @Test func retryNeedsARetryableErrorAndAnAction() {
        for code in [SyzygyErrorCode.timeout, .serverError, .networkUnavailable] {
            #expect(ErrorStateView.retry(for: FakeError(code: code)) {} != nil)
        }
        #expect(ErrorStateView.retry(for: FakeError(code: .notFound)) {} == nil)
        #expect(ErrorStateView.retry(for: FakeError(), action: nil) == nil)
        #expect(SyzygyStrings.default.somethingWentWrong == "Something went wrong")
    }

    @Test func errorViewIsTallerWithRetry() throws {
        let retryable = try render(ErrorStateView(error: FakeError(), retryAction: {}))
        let final = try render(ErrorStateView(error: FakeError(code: .notFound), retryAction: {}))
        #expect(retryable.height > final.height)
    }

    @Test func noValuePhases() {
        #expect(NoValuePhase(LoadState<Int>()) == .loading)
        #expect(NoValuePhase(LoadState<Int>.empty) == .empty)
        #expect(NoValuePhase(LoadState<Int>().fail(FakeError())) == .failed)
    }

    @Test func contentStaysUpWithANoticeWhenARefreshFails() throws {
        var shown: [Int] = []
        func height(_ state: LoadState<Int>) throws -> Int {
            try render(LoadStateView(state) { value in
                Text("\(value)").onAppear {}
                    .frame(height: { shown.append(value); return 40 }())
            }).height
        }
        let loaded = try height(.loaded(value: 1))
        let refreshing = try height(.loading(previous: 2))
        let failed = try height(.failed(error: FakeError(), previous: 3))
        #expect(refreshing == loaded)
        #expect(failed > loaded)
        #expect(Set(shown) == [1, 2, 3])
    }

    @Test func theNoticeOffersRetryOnlyForARetryableError() throws {
        func height(_ code: SyzygyErrorCode, retry: (() -> Void)?) throws -> Int {
            let state = LoadState<Int>.failed(error: FakeError(code: code), previous: 1)
            return try render(LoadStateView(state, retry: retry) { Text("\($0)") }).height
        }
        let plain = try height(.notFound, retry: {})
        #expect(try height(.timeout, retry: {}) > plain)
        #expect(try height(.timeout, retry: nil) == plain)
    }

    @Test func offlineOnlyWhenDisconnectedAndFollowsChanges() async {
        let provider = CountingProvider()
        var watcher: ConnectivityWatcher? = ConnectivityWatcher(provider: provider)
        #expect(watcher?.isOffline == false)
        provider.base.state = .disconnected
        await eventually { watcher?.isOffline == true }
        #expect(watcher?.isOffline == true)
        provider.base.state = .unknown
        await eventually { watcher?.isOffline == false }
        #expect(watcher?.isOffline == false)
        provider.base.state = .disconnected
        await eventually { watcher?.isOffline == true }
        #expect(ConnectivityWatcher(provider: provider).isOffline)
        watcher = nil
        #expect(provider.disposals == 0)
    }

    @Test func nextPageOnlyWhenLoadedWithMore() {
        let more = Page(items: [1, 2], totalCount: 4, pageNumber: 1, pageSize: 2)
        let last = Page(items: [3, 4], totalCount: 4, pageNumber: 2, pageSize: 2)
        func position(_ state: LoadState<Page<Int>>) -> PagePosition? { PagePosition.next(after: state, id: \.self) }
        #expect(position(.loaded(value: more))?.pageNumber == 1)
        #expect(position(.loaded(value: more)) == position(.loaded(value: more)))
        let reloaded = Page(items: [5, 6], totalCount: 4, pageNumber: 1, pageSize: 2)
        #expect(position(.loaded(value: more)) != position(.loaded(value: reloaded)))
        #expect(position(.loaded(value: last)) == nil)
        #expect(position(.loading(previous: more)) == nil)
        #expect(position(.failed(error: FakeError(), previous: more)) == nil)
        #expect(position(.empty) == nil)
        #expect(PagePosition.isForgotten(by: LoadState<Page<Int>>()))
        #expect(PagePosition.isForgotten(by: LoadState.failed(error: FakeError(), previous: more)))
        #expect(!PagePosition.isForgotten(by: LoadState.loading(previous: more)))
        #expect(!PagePosition.isForgotten(by: LoadState.loaded(value: more)))
    }

    #if os(iOS)
    private func page(_ number: Int, of total: Int) -> Page<Int> {
        Page(items: Array((number - 1) * 3..<number * 3), totalCount: total * 3, pageNumber: number, pageSize: 3)
    }

    @Test func pagedListAsksWhenTheLastRowAppearsAndStopsAtTheEnd() async {
        let box = Box(LoadState<Page<Int>>.loaded(value: page(1, of: 3)))
        var asked: [Int] = []
        let host = Host(Bound(box: box) { state in
            PagedList(state.wrappedValue, id: \.self, loadNext: {
                let next = (state.wrappedValue.value?.pageNumber ?? 0) + 1
                asked.append(next)
                state.wrappedValue = state.wrappedValue.startLoading()
                state.wrappedValue = appendPage(current: state.wrappedValue, next: page(next, of: 3))
            }, retry: {}, row: { Text("\($0)") })
        })
        await eventually { box.value.value?.pageNumber == 3 }
        await host.settle()
        #expect(asked == [2, 3])
    }

    @Test func pagedListAsksOncePerPageAndAgainAfterAReload() async {
        let box = Box(LoadState<Page<Int>>.loaded(value: page(1, of: 3)))
        var asked = 0
        let host = Host(Bound(box: box) { state in
            PagedList(state.wrappedValue, id: \.self, loadNext: { asked += 1 }, retry: {}, row: { Text("\($0)") })
        })
        await eventually { asked == 1 }
        // The same page given again, as after an answer that was already there.
        box.value = box.value.startLoading()
        await host.settle()
        box.value = .loaded(value: page(1, of: 3))
        await host.settle()
        #expect(asked == 1)
        // A reload from nothing.
        box.value = LoadState()
        await host.settle()
        box.value = .loaded(value: page(1, of: 3))
        await eventually { asked == 2 }
        await host.settle()
        #expect(asked == 2)
    }

    @Test func pagedListWaitsWhileLoadingOrFailed() async {
        for state: LoadState<Page<Int>> in [
            .loading(previous: page(1, of: 3)),
            .failed(error: FakeError(), previous: page(1, of: 3))
        ] {
            var asked = 0
            let host = Host(PagedList(state, id: \.self, loadNext: { asked += 1 }, retry: {}, row: { Text("\($0)") }))
            await host.settle()
            await host.settle()
            #expect(asked == 0)
        }
    }
    #endif
}

@Suite("Dates")
@MainActor
struct DateTests {
    private let formatter = SyzygyDateFormatter(
        locale: Locale(identifier: "en_US"),
        timeZone: TimeZone(identifier: "UTC") ?? .gmt
    )
    /// 28 December 2026, 14:30 UTC.
    private let moment = SyzygyTimestamp(millisecondsSinceEpoch: 1_798_468_200_000)

    private func later(_ seconds: Int64) -> SyzygyTimestamp {
        SyzygyTimestamp(millisecondsSinceEpoch: moment.millisecondsSinceEpoch + seconds * 1000)
    }

    private func text(_ style: SyzygyDateStyle, now: SyzygyTimestamp? = nil) -> String {
        formatter.format(timestamp: moment, style: style, now: now ?? moment)
            .replacingOccurrences(of: "\u{202F}", with: " ")
    }

    @Test func stylesFollowTheLocaleAndTimeZone() {
        #expect(text(.short) == "12/28/26")
        #expect(text(.medium) == "Dec 28, 2026")
        #expect(text(.time) == "2:30 PM")
        var indian = formatter
        indian.timeZone = TimeZone(identifier: "Asia/Kolkata") ?? .gmt
        #expect(indian.format(timestamp: moment, style: .time, now: moment)
            .replacingOccurrences(of: "\u{202F}", with: " ") == "8:00 PM")
    }

    @Test func relativeCountsFromNow() {
        #expect(text(.relative, now: later(7200)) == "2 hours ago")
        #expect(text(.relative, now: later(-7200)) == "in 2 hours")
    }

    @Test(arguments: [
        (0, "now"), (59, "now"), (-59, "now"), (60, "1 minute ago"), (-119, "in 1 minute"),
        (3599, "59 minutes ago"), (3600, "1 hour ago"), (86_399, "23 hours ago"), (86_400, "1 day ago"),
        (-86_400, "in 1 day"), (21 * 86_400, "21 days ago"), (800 * 86_400, "800 days ago")
    ] as [(Int64, String)])
    func relativeUsesWholeMinutesHoursAndDays(seconds: Int64, expected: String) {
        #expect(text(.relative, now: later(seconds)) == expected)
    }

    @Test func fieldAndTextUseTheFormatter() {
        let date = DatePickerField(label: "Day", date: .constant(moment.date), formatter: formatter)
        #expect(date.shownText == "Dec 28, 2026")
        #expect(FormattedDateText(moment, style: .short, formatter: formatter).text == "12/28/26")
    }
}

@Suite("Button tracking")
@MainActor
struct ButtonTrackingTests {
    private typealias Make = (String?, MockLogger, SpyAnalyticsProvider, @escaping () -> Void) -> () -> Void

    private let buttons: [Make] = [
        { PrimaryButton("T", trackingName: $0, logger: $1, analytics: $2, action: $3).tap },
        { SecondaryButton("T", trackingName: $0, logger: $1, analytics: $2, action: $3).tap },
        { DestructiveButton("T", trackingName: $0, logger: $1, analytics: $2, action: $3).tap },
        { GhostButton("T", trackingName: $0, logger: $1, analytics: $2, action: $3).tap },
        { IconButton(systemImage: "x", accessibilityLabel: "T", trackingName: $0, logger: $1,
                     analytics: $2, action: $3).tap },
        { FloatingActionButton(systemName: "x", accessibilityLabel: "T", trackingName: $0, logger: $1,
                               analytics: $2, action: $3).tap },
        { FloatingActionButton(icon: Image(systemName: "x"), accessibilityLabel: "T", trackingName: $0,
                               logger: $1, analytics: $2, action: $3).tap },
        { BackButton(trackingName: $0, logger: $1, analytics: $2, action: $3).tap }
    ]

    @Test func aNamedTapIsLoggedAndTracked() {
        for make in buttons {
            let logger = MockLogger()
            let analytics = SpyAnalyticsProvider()
            var runs = 0
            make("save", logger, analytics) { runs += 1 }()
            #expect(runs == 1)
            #expect(logger.entries.map(\.message) == ["Button tapped"])
            #expect(logger.entries.first?.level == .info)
            #expect(logger.entries.first?.metadata == ["button": "save"])
            #expect(analytics.trackedEvents.map(\.name) == ["button_tap"])
            #expect(analytics.trackedEvents.first?.properties == ["button": "save"])
        }
    }

    @Test(arguments: [nil, "", "  \n "] as [String?])
    func withoutANameNothingIsRecorded(name: String?) {
        for make in buttons {
            let logger = MockLogger()
            let analytics = SpyAnalyticsProvider()
            var runs = 0
            make(name, logger, analytics) { runs += 1 }()
            #expect(runs == 1)
            #expect(logger.entries.isEmpty)
            #expect(analytics.trackedEvents.isEmpty)
        }
    }
}

@Suite("Phone numbers by country")
struct PhoneByCountryTests {
    @Test(arguments: [
        ("+1", "5551234567", "(555) 123 - 4567"),
        ("+44", "7911123456", "7911 123456"),
        ("+44", "2079460958", "20 7946 0958"),
        ("+91", "9876543210", "98765 43210"),
        ("+91", "987654", "98765 4"),
        ("+91", "12345678901", "12345678901"),
        ("+49", "123", "123"),
        ("+49", "1234567", "123 4567"),
        ("+49", "12345678", "123 456 78"),
        ("+1", "1234567890123456", "1234567890123456")
    ])
    func table(dialCode: String, digits: String, result: String) {
        #expect(PhoneNumberParser.format(digits, dialCode: dialCode) == result)
    }

    @Test func numbersNotToGroupAreUnchangedAndNothingIsDropped() {
        #expect(PhoneNumberParser.format("", dialCode: "+44").isEmpty)
        #expect(PhoneNumberParser.format("+447911123456", dialCode: "+44") == "+447911123456")
        #expect(PhoneNumberParser.format("07911123456", dialCode: "+44") == "07911123456")
        for dialCode in ["+1", "+44", "+91", "+49"] {
            for given in ["1234567890123456", "+44 (20) 7946-0958", "12-34567-89012-34567"] {
                #expect(PhoneNumberParser.format(given, dialCode: dialCode) == given)
            }
        }
        #expect(PhoneNumberParser.format("123456789012345", dialCode: "+49") == "123 456 789 012 345")
        for number in ["1", "5551", "5551234567", "555123456789"] {
            #expect(PhoneNumberParser.format(number, dialCode: "+1") == PhoneNumberParser.format(number))
        }
    }

    @Test func anyDecimalDigitCountsAndSuperscriptsDoNot() {
        #expect(PhoneNumberParser.format("\u{0669}\u{0668}\u{0967}\u{FF12}3456", dialCode: "+91") == "98123 456")
        #expect(PhoneNumberParser.sanitize("5\u{00B2}5\u{00BD}5\u{2460}") == "555")
        #expect(PhoneNumberParser.format("12\u{00B3}4567", dialCode: "+49") == "124 567")
    }

    @Test func aLeadingPlusKeepsTheTextAsGiven() {
        for given in [" +91 98765", "(+44) 20", "\u{FF0B}4917", " ( (+1"] {
            #expect(PhoneNumberParser.format(given, dialCode: "+91") == given)
        }
        #expect(PhoneNumberParser.format("tel: +1234567", dialCode: "+49") == "123 4567")
        for dialCode in ["+1", "+44", "+91", "+49"] {
            #expect(PhoneNumberParser.format("abc ()", dialCode: dialCode).isEmpty)
        }
    }

    @Test @MainActor func formattedTextIsWhat350Reported() {
        let input = PhoneInput(
            label: "Phone",
            selectedCountry: .constant(PhoneCountry.defaultCountries[2]),
            digits: .constant("2079460958")
        )
        #expect(input.formattedText == PhoneNumberParser.format("2079460958"))
    }

    #if os(iOS)
    @Test @MainActor func theInputGroupsForTheChosenCountry() async throws {
        let country = Box(PhoneCountry.defaultCountries[2])
        let digits = Box("2079460958")
        let host = Host(Bound(box: country) { selected in
            PhoneInput(label: "Phone", selectedCountry: selected, digits: .constant(digits.value))
        })
        await host.settle()
        #expect(try host.textField().text == "20 7946 0958")
        country.value = PhoneCountry.defaultCountries[9]
        await host.settle()
        #expect(try host.textField().text == "20794 60958")
    }
    #endif
}
