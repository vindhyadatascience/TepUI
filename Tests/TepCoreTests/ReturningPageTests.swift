import Observation
import Testing
@testable import TepCore

@Observable
@MainActor
private final class ReturningSharedAppModel {
    var tick: Int = 0
}

@Observable
@MainActor
private final class ObservableTabRouter {
    var selectedTab: Int = 0
    var sharedCounter: Int = 0
}

@Suite("A page that comes back")
@MainActor
struct ReturningPageTests {
    @MainActor
    private final class Log {
        static let shared = Log()
        var lines: [String] = []
    }

    private struct Row: View {
        let number: Int
        var body: some View { HStack { Text(verbatim: "Row \(number)"); Text("more") } }
    }

    private struct Tabs: View {
        let log: Log
        @State private var tab = 0

        var body: some View {
            TabView(selection: $tab) {
                Text("first").tabItem { Text("First") }.tag(0)
                VStack {
                    ForEach(0..<50, id: \.self) { Row(number: $0) }
                    ForEach(0..<2, id: \.self) { number in
                        // Captures nothing, so that the rows are kept.
                        Row(number: number).onAppear { Log.shared.lines.append("row \(number)") }
                    }
                    Text("goes").onDisappear { log.lines.append("gone") }
                    Text("works").task { log.lines.append("task") }
                }
                .tabItem { Text("Second") }.tag(1)
            }
        }
    }

    @Test("What is in it appears again, and only that is evaluated")
    func appears() async throws {
        let log = Log.shared, backend = MockBackend(autoFlush: true), reconciler = Reconciler(backend: backend)
        reconciler.mount(Tabs(log: log))
        let tabs = try #require(backend.findFirst(kind: .tabView)).handle
        func show(_ tab: Int) async throws -> UInt64 {
            let before = reconciler.evaluationCount
            backend.selectOption(tabs, index: tab)
            for _ in 0..<20 { await Task.yield() }
            defer { log.lines = [] }
            #expect(log.lines.sorted() == (tab == 1 ? ["row 0", "row 1", "task"] : ["gone"]))
            return reconciler.evaluationCount - before
        }
        let first = try await show(1)
        _ = try await show(0)
        let second = try await show(1)
        _ = try await show(0)
        let third = try await show(1)
        #expect(first > 50 && second < 20 && third < 20, "\(first), \(second), \(third)")
    }

    private struct StatefulPage: View {
        let name: String
        @State private var taps = 0
        var body: some View {
            Button("\(name): \(taps)") { taps += 1 }
        }
    }

    private struct DynamicTabs: View {
        @State private var selected = 0
        @State private var showMiddle = true

        var body: some View {
            VStack {
                Button("Toggle Middle") { showMiddle.toggle() }
                TabView(selection: $selected) {
                    StatefulPage(name: "One").tabItem { Text("One") }.tag(0)
                    if showMiddle {
                        StatefulPage(name: "Two").tabItem { Text("Two") }.tag(1)
                    }
                    StatefulPage(name: "Three").tabItem { Text("Three") }.tag(2)
                }
            }
        }
    }

    @Test("Visited tabs keep live widgets across switches and destroy removed tabs cleanly")
    func visitedTabsPreservedAndRemovedTabsDestroyed() throws {
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(DynamicTabs())

        let tabs = try #require(backend.findFirst(kind: .tabView)).handle

        // Visit tab 0 and mutate its state
        let btn0 = try #require(backend.findWidgets { $0.descriptor.properties.title == "One: 0" }.first).handle
        backend.tap(btn0)
        reconciler.flushIfNeeded()
        #expect(backend.findWidgets { $0.descriptor.properties.title == "One: 1" }.count == 1)

        // Visit tab 1 ("Two") and mutate its state
        backend.selectOption(tabs, index: 1)
        reconciler.flushIfNeeded()
        let btn1 = try #require(backend.findWidgets { $0.descriptor.properties.title == "Two: 0" }.first).handle
        backend.tap(btn1)
        reconciler.flushIfNeeded()
        #expect(backend.findWidgets { $0.descriptor.properties.title == "Two: 1" }.count == 1)

        // Tab 0's widget stays alive in backend.widgets (not destroyed on switch)
        #expect(backend.widgets[btn0] != nil)

        // Switch to tab 2 ("Three"): both tab 0 and tab 1 remain alive in backend.widgets
        backend.selectOption(tabs, index: 2)
        reconciler.flushIfNeeded()
        #expect(backend.widgets[btn0] != nil)
        #expect(backend.widgets[btn1] != nil)

        // Dynamically remove middle tab while on tab 2: tab 1's widget MUST be destroyed
        let toggle = try #require(backend.findWidgets { $0.descriptor.properties.title == "Toggle Middle" }.first).handle
        backend.tap(toggle)
        reconciler.flushIfNeeded()
        #expect(backend.widgets[btn1] == nil)
        #expect(backend.widgets[btn0] != nil)

        // Switch back to tab 0: state and widget handle are preserved
        backend.selectOption(tabs, index: 0)
        reconciler.flushIfNeeded()
        let returnedBtn0 = try #require(backend.findWidgets { $0.descriptor.properties.title == "One: 1" }.first).handle
        #expect(returnedBtn0 == btn0)
    }

    @MainActor
    private final class EvalCounter {
        var counts: [String: Int] = [:]
        func hit(_ key: String) { counts[key, default: 0] += 1 }
    }

    private struct TrackedTabBody: View {
        let name: String
        let label: String
        let counter: EvalCounter

        var body: some View {
            counter.hit(name)
            return VStack {
                Text(verbatim: "\(name): \(label)")
                ForEach(0..<30, id: \.self) { i in
                    Text(verbatim: "\(name)-\(i)")
                }
            }
        }
    }

    private struct NavTabsScreen: View {
        let counter: EvalCounter
        @State private var selected = 0
        @State private var labelA = "v1"
        @State private var pathA: [Int] = []
        @State private var pathB: [Int] = []

        var body: some View {
            VStack {
                Button("Bump A") { labelA = "v2" }
                TabView(selection: $selected) {
                    Tab("First", systemImage: "house", value: 0) {
                        NavigationStack(path: $pathA) {
                            TrackedTabBody(name: "A", label: labelA, counter: counter)
                        }
                    }
                    Tab("Second", systemImage: "gear", value: 1) {
                        NavigationStack(path: $pathB) {
                            TrackedTabBody(name: "B", label: "static", counter: counter)
                        }
                    }
                }
            }
        }
    }

    @Test("Warm tab switch skips unchanged NavigationStack tab reconciliation and still updates changed inputs")
    func warmTabSwitchSkipsUnchangedTabAndReflectsInputChanges() throws {
        let counter = EvalCounter()
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(NavTabsScreen(counter: counter))

        let tabs = try #require(backend.findFirst(kind: .tabView)).handle
        #expect(counter.counts["A"] == 1)
        #expect(counter.counts["B"] == nil)

        // First visit to tab 1 (cold)
        backend.selectOption(tabs, index: 1)
        reconciler.flushIfNeeded()
        #expect(counter.counts["B"] == 1)

        // Warm return to tab 0: unchanged inputs -> skipped completely (body does not re-run)
        let evalsBeforeReturn0 = reconciler.evaluationCount
        backend.selectOption(tabs, index: 0)
        reconciler.flushIfNeeded()
        #expect(counter.counts["A"] == 1)
        #expect(reconciler.evaluationCount - evalsBeforeReturn0 < 8)

        // Warm return to tab 1: unchanged inputs -> skipped completely
        let evalsBeforeReturn1 = reconciler.evaluationCount
        backend.selectOption(tabs, index: 1)
        reconciler.flushIfNeeded()
        #expect(counter.counts["B"] == 1)
        #expect(reconciler.evaluationCount - evalsBeforeReturn1 < 8)

        // Mutate input passed into tab 0 while on tab 1, then switch back to tab 0 -> MUST update!
        let bumpBtn = try #require(backend.findWidgets { $0.descriptor.properties.title == "Bump A" }.first).handle
        backend.tap(bumpBtn)
        reconciler.flushIfNeeded()
        backend.selectOption(tabs, index: 0)
        reconciler.flushIfNeeded()
        #expect(counter.counts["A"] == 2)
        #expect(backend.findWidgets { $0.descriptor.properties.text == "A: v2" }.count == 1)
    }

    private struct SharedModelTabBody: View {
        let name: String
        let idx: Int
        let showDetail: Bool
        let model: ReturningSharedAppModel
        let counter: EvalCounter
        let lifecycleLog: Log

        var body: some View {
            counter.hit(name)
            return VStack {
                Text(verbatim: "Header \(idx)")
                    .padding(8)
                if showDetail {
                    Text(verbatim: "\(name) tick=\(model.tick)")
                    ForEach(0..<40, id: \.self) { i in
                        Text(verbatim: "\(name)-row-\(i)")
                    }
                } else {
                    Text(verbatim: "Empty \(idx)")
                }
            }
            .navigationTitle("Title \(idx)")
            .onAppear { lifecycleLog.lines.append("appear-\(idx)") }
            .onDisappear { lifecycleLog.lines.append("disappear-\(idx)") }
            .task { lifecycleLog.lines.append("task-\(idx)") }
        }
    }

    private struct RichFiveTabScreen: View {
        let model: ReturningSharedAppModel
        let counter: EvalCounter
        let lifecycleLog: Log
        @State private var selected = 0
        @State private var showDetail = true
        @State private var paths: [[Int]] = Array(repeating: [], count: 5)

        var body: some View {
            TabView(selection: $selected) {
                ForEach(0..<5, id: \.self) { idx in
                    NavigationStack(path: $paths[idx]) {
                        SharedModelTabBody(
                            name: "Tab\(idx)",
                            idx: idx,
                            showDetail: showDetail,
                            model: model,
                            counter: counter,
                            lifecycleLog: lifecycleLog
                        )
                    }
                    .tabItem { Text(verbatim: "T\(idx)") }
                    .tag(idx)
                }
            }
            .environment(model)
            .tint(.blue)
        }
    }

    @Test("Warm 5-tab switch with lifecycle hooks, modifiers, tuples, and conditionals skips tab body re-evaluation")
    func warmFiveTabSwitchWithLifecycleHooksAndWrappers() async throws {
        let model = ReturningSharedAppModel()
        let counter = EvalCounter()
        let log = Log()
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(RichFiveTabScreen(model: model, counter: counter, lifecycleLog: log))

        let tabs = try #require(backend.findFirst(kind: .tabView)).handle
        // Cold visit all 5 tabs
        for idx in 1..<5 {
            backend.selectOption(tabs, index: idx)
            reconciler.flushIfNeeded()
        }
        for _ in 0..<20 { await Task.yield() }
        for idx in 0..<5 {
            #expect(counter.counts["Tab\(idx)"] == 1)
        }
        log.lines.removeAll()

        // 20 warm switches across all 5 tabs: ZERO tab body evaluations, lifecycle hooks still fire
        let evalsBefore = reconciler.evaluationCount
        for step in 0..<20 {
            let target = step % 5
            backend.selectOption(tabs, index: target)
            reconciler.flushIfNeeded()
        }
        for _ in 0..<20 { await Task.yield() }
        let evalsDelta = reconciler.evaluationCount - evalsBefore

        for idx in 0..<5 {
            #expect(counter.counts["Tab\(idx)"] == 1, "Tab\(idx) body must not re-evaluate on warm switches")
        }
        // Only the outer root + TabView + wrappers should evaluate (< 12 per switch across 20 switches)
        #expect(evalsDelta < 240, "Expected tiny eval delta across 20 warm switches, got \(evalsDelta)")
        #expect(log.lines.contains("appear-0"))
        #expect(log.lines.contains("disappear-4"))
        #expect(log.lines.contains("task-0"))
    }

    @Test("Inactive tabs defer shared @Observable updates until activated")
    func inactiveTabsDeferObservableUpdatesUntilActivated() throws {
        let model = ReturningSharedAppModel()
        let counter = EvalCounter()
        let log = Log()
        let backend = MockBackend(autoFlush: true)
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(RichFiveTabScreen(model: model, counter: counter, lifecycleLog: log))

        let tabs = try #require(backend.findFirst(kind: .tabView)).handle
        for idx in 1..<5 {
            backend.selectOption(tabs, index: idx)
            reconciler.flushIfNeeded()
        }
        // Return to tab 0
        backend.selectOption(tabs, index: 0)
        reconciler.flushIfNeeded()
        for idx in 0..<5 {
            #expect(counter.counts["Tab\(idx)"] == 1)
        }

        // Mutate shared @Observable 4 times while on tab 0
        for step in 1...4 {
            model.tick = step
            reconciler.flushIfNeeded()
        }

        // Only active tab 0 should have re-evaluated; inactive tabs 1..4 stay at 1
        #expect(counter.counts["Tab0"] == 5)
        for idx in 1..<5 {
            #expect(counter.counts["Tab\(idx)"] == 1, "Inactive Tab\(idx) must not evaluate while hidden")
        }
        #expect(backend.findWidgets { $0.descriptor.properties.text == "Tab0 tick=4" }.count == 1)

        // Switch to tab 2 -> deferred dirty node resumes immediately and shows tick=4
        backend.selectOption(tabs, index: 2)
        reconciler.flushIfNeeded()
        #expect(counter.counts["Tab2"] == 2)
        #expect(backend.findWidgets { $0.descriptor.properties.text == "Tab2 tick=4" }.count == 1)
        // Still-hidden tabs 1, 3, 4 remain untouched
        #expect(counter.counts["Tab1"] == 1)
        #expect(counter.counts["Tab3"] == 1)
        #expect(counter.counts["Tab4"] == 1)
    }

    @Test("SameInputs compares core environment, modifier, tuple, and conditional structures accurately")
    func sameInputsCoversCoreStructures() {
        #expect(!SameInputs.comparison(of: EnvironmentValues.self).isNever)
        #expect(!SameInputs.comparison(of: ModifierContext.Values.self).isNever)

        let t1 = TupleView(Text("A"), Text("B"))
        let t2 = TupleView(Text("A"), Text("B"))
        let t3 = TupleView(Text("A"), Text("C"))
        #expect(SameInputs.areSame(t1, t2))
        #expect(!SameInputs.areSame(t1, t3))

        let c1: _ConditionalView<Text, Text> = .first(Text("Yes"))
        let c2: _ConditionalView<Text, Text> = .first(Text("Yes"))
        let c3: _ConditionalView<Text, Text> = .second(Text("No"))
        #expect(SameInputs.areSame(c1, c2))
        #expect(!SameInputs.areSame(c1, c3))

        let m1 = Text("Hi").navigationTitle("Title").padding(12)
        let m2 = Text("Hi").navigationTitle("Title").padding(12)
        let m3 = Text("Hi").navigationTitle("Other").padding(12)
        #expect(SameInputs.areSame(m1, m2))
        #expect(!SameInputs.areSame(m1, m3))

        let obj = ReturningSharedAppModel()
        let e1 = Text("Hi").environment(obj).tint(.blue)
        let e2 = Text("Hi").environment(obj).tint(.blue)
        let e3 = Text("Hi").environment(obj).tint(.red)
        #expect(SameInputs.areSame(e1, e2))
        #expect(!SameInputs.areSame(e1, e3))
    }

    private struct LazyListRowItem: Identifiable, Equatable {
        let id: Int
        let title: String
        let detail: String
    }

    private struct LazyListRowLabel: View {
        let item: LazyListRowItem
        let counter: EvalCounter

        var body: some View {
            counter.hit("row-\(item.id)")
            return HStack {
                VStack(alignment: .leading) {
                    Text(verbatim: item.title)
                    Text(verbatim: item.detail)
                }
                Spacer()
                Text(verbatim: "#\(item.id)")
            }
            .padding(6)
        }
    }

    private struct LazyListScreen: View {
        @State var items: [LazyListRowItem]
        @State var headerTick = 0
        @State var selectedID: Int?
        let captureSelfInRows: Bool
        let rowCounter: EvalCounter?

        init(items: [LazyListRowItem], captureSelfInRows: Bool, rowCounter: EvalCounter? = nil) {
            self._items = State(initialValue: items)
            self.captureSelfInRows = captureSelfInRows
            self.rowCounter = rowCounter
        }

        var body: some View {
            VStack(spacing: 4) {
                HStack {
                    Text(verbatim: "Header \(headerTick)")
                    Button("Bump Header") { headerTick += 1 }
                    Button("Edit Row 0") {
                        items[0] = LazyListRowItem(id: 0, title: "Updated 0", detail: "changed")
                    }
                }
                if captureSelfInRows {
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(items) { item in
                                Button {
                                    selectedID = item.id
                                } label: {
                                    LazyListRowLabel(item: item, counter: rowCounter!)
                                }
                            }
                        }
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            ForEach(items) { item in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(verbatim: item.title)
                                        Text(verbatim: item.detail)
                                    }
                                    Spacer()
                                    Text(verbatim: "#\(item.id)")
                                }
                                .padding(6)
                            }
                        }
                    }
                }
            }
        }
    }

    @Test("Windowed LazyVStack ForEach skips unchanged rows and composite row subtrees on parent state updates")
    func windowedLazyForEachSkipsUnchangedSubtrees() throws {
        let initialItems = (0..<200).map { LazyListRowItem(id: $0, title: "Item \($0)", detail: "Detail \($0)") }

        // 1. Plain windowed ForEach: bumping unrelated header state must hit showsSameRows (zero row evals)
        let plainBackend = MockBackend(autoFlush: true)
        plainBackend.buildsRowsLazily = true
        let plainReconciler = Reconciler(backend: plainBackend)
        plainReconciler.mount(LazyListScreen(items: initialItems, captureSelfInRows: false))
        let plainInitialEvals = plainReconciler.evaluationCount
        #expect(plainInitialEvals > 150)

        let bumpPlain = try #require(plainBackend.findWidgets { $0.descriptor.properties.title == "Bump Header" }.first).handle
        let plainBefore = plainReconciler.evaluationCount
        plainBackend.tap(bumpPlain)
        plainReconciler.flushIfNeeded()
        let plainDelta = plainReconciler.evaluationCount - plainBefore
        #expect(plainDelta < 20, "Unchanged windowed ForEach should skip row re-evaluation, got \(plainDelta) evals")
        #expect(plainBackend.findWidgets { $0.descriptor.properties.text == "Header 1" }.count == 1)

        // Mutating row 0 must still propagate immediately
        let editPlain = try #require(plainBackend.findWidgets { $0.descriptor.properties.title == "Edit Row 0" }.first).handle
        plainBackend.tap(editPlain)
        plainReconciler.flushIfNeeded()
        #expect(plainBackend.findWidgets { $0.descriptor.properties.text == "Updated 0" }.count == 1)

        // 2. Closure-capturing windowed ForEach with composite row labels:
        //    unchanged composite row labels must short-circuit via _EvaluatedInputs without re-evaluating row bodies
        let rowCounter = EvalCounter()
        let capBackend = MockBackend(autoFlush: true)
        capBackend.buildsRowsLazily = true
        let capReconciler = Reconciler(backend: capBackend)
        capReconciler.mount(LazyListScreen(items: initialItems, captureSelfInRows: true, rowCounter: rowCounter))
        let capInitialEvals = capReconciler.evaluationCount
        #expect(capInitialEvals > 200)
        let initialRowCounts = rowCounter.counts
        #expect(!initialRowCounts.isEmpty)

        let bumpCap = try #require(capBackend.findWidgets { $0.descriptor.properties.title == "Bump Header" }.first).handle
        let capBefore = capReconciler.evaluationCount
        capBackend.tap(bumpCap)
        capReconciler.flushIfNeeded()
        let capDelta = capReconciler.evaluationCount - capBefore
        #expect(rowCounter.counts == initialRowCounts, "Unchanged composite row labels must not re-evaluate")
        #expect(capDelta < capInitialEvals / 3, "Composite row labels should short-circuit, got \(capDelta) vs initial \(capInitialEvals)")

        let editCap = try #require(capBackend.findWidgets { $0.descriptor.properties.title == "Edit Row 0" }.first).handle
        capBackend.tap(editCap)
        capReconciler.flushIfNeeded()
        #expect(rowCounter.counts["row-0"] == (initialRowCounts["row-0"] ?? 0) + 1)
        #expect(capBackend.findWidgets { $0.descriptor.properties.text == "Updated 0" }.count == 1)
    }

    private struct WrappedTabRoot: View {
        let name: String
        let items: [LazyListRowItem]
        let router: ObservableTabRouter
        let counter: EvalCounter

        var body: some View {
            counter.hit(name)
            return VStack(spacing: 4) {
                Text(verbatim: "\(name) count=\(router.sharedCounter)")
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(items) { item in
                            HStack {
                                Text(verbatim: item.title)
                                Spacer()
                                Text(verbatim: item.detail)
                            }
                            .padding(4)
                        }
                    }
                }
            }
            .navigationTitle(name)
        }
    }

    private struct WrappedFiveTabScreen: View {
        let router: ObservableTabRouter
        let items: [LazyListRowItem]
        let counter: EvalCounter
        @State private var showSheet = false
        @State private var showAlert = false

        var body: some View {
            @Bindable var bindableRouter = router
            TabView(selection: $bindableRouter.selectedTab) {
                ForEach(0..<5, id: \.self) { idx in
                    NavigationStack {
                        WrappedTabRoot(name: "Pane\(idx)", items: items, router: router, counter: counter)
                    }
                    .environment(router)
                    .sheet(isPresented: $showSheet) { Text(verbatim: "Sheet \(idx)") }
                    .alert("Notice", isPresented: $showAlert) { Button("OK") {} }
                    .onAppear { _ = router.selectedTab }
                    .tabItem { Text(verbatim: "P\(idx)") }
                    .tag(idx)
                }
            }
        }
    }

    @Test("Warm tab switches with @Observable selection, sheets, alerts, onAppear, and lazy lists avoid full-subtree flush evals")
    func warmObservableTabSwitchesWithWrappersAndDeferredDirtyAvoidSubtreeWalks() throws {
        let router = ObservableTabRouter()
        let items = (0..<120).map { LazyListRowItem(id: $0, title: "Row \($0)", detail: "Info \($0)") }
        let counter = EvalCounter()
        let backend = MockBackend(autoFlush: true)
        backend.buildsRowsLazily = true
        let reconciler = Reconciler(backend: backend)
        reconciler.mount(WrappedFiveTabScreen(router: router, items: items, counter: counter))

        let tabs = try #require(backend.findFirst(kind: .tabView)).handle
        // Cold visit all 5 tabs
        for idx in 1..<5 {
            backend.selectOption(tabs, index: idx)
            reconciler.flushIfNeeded()
        }
        for idx in 0..<5 {
            #expect(counter.counts["Pane\(idx)"] == 1)
        }

        // Warm switches across all 5 tabs: even with .environment + .sheet + .alert + .onAppear wrappers,
        // tab bodies must NOT re-evaluate and total evals per switch must stay tiny
        let beforeWarm = reconciler.evaluationCount
        for idx in [0, 1, 2, 3, 4, 0, 2, 4, 1, 3] {
            backend.selectOption(tabs, index: idx)
            reconciler.flushIfNeeded()
        }
        let warmDelta = reconciler.evaluationCount - beforeWarm
        for idx in 0..<5 {
            #expect(counter.counts["Pane\(idx)"] == 1, "Pane\(idx) must not re-evaluate on warm switch")
        }
        #expect(warmDelta < 200, "Expected tiny evals across 10 warm switches with wrappers, got \(warmDelta)")

        // Mutate shared @Observable while on tab 3, then switch to tab 1:
        // tab 1's root re-evaluates once, but its unchanged windowed LazyVStack/ForEach skips all rows!
        router.sharedCounter = 7
        reconciler.flushIfNeeded()
        #expect(counter.counts["Pane3"] == 2)
        #expect(counter.counts["Pane1"] == 1)

        let beforeDeferredSwitch = reconciler.evaluationCount
        backend.selectOption(tabs, index: 1)
        reconciler.flushIfNeeded()
        let deferredSwitchDelta = reconciler.evaluationCount - beforeDeferredSwitch
        #expect(counter.counts["Pane1"] == 2)
        #expect(backend.findWidgets { $0.descriptor.properties.text == "Pane1 count=7" }.count == 1)
        #expect(deferredSwitchDelta < 35, "Resuming deferred dirty tab root must skip unchanged lazy rows, got \(deferredSwitchDelta) evals")
    }
}
