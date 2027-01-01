// SwiftUI-compatible .tag(...), .tabItem { ... }, interactive TabView(selection:),
// and @ViewBuilder Picker with automatic option/tag extraction.

// MARK: - Label & Option Extraction Protocols

@MainActor
struct _ExtractedLabel {
    var title: String
    var systemImage: String?
}

@MainActor
protocol _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel
}

extension Text: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        _ExtractedLabel(title: content, systemImage: nil)
    }
}

extension Label: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        _ExtractedLabel(title: title, systemImage: systemImage.isEmpty ? nil : systemImage)
    }
}

extension Button: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        _ExtractedLabel(title: title ?? "", systemImage: systemImage)
    }
}

extension TupleView: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        var title = ""
        var systemImage: String?
        for child in repeat each value {
            if let provider = child as? any _LabelDescriptorProvider {
                let extracted = provider._extractLabel()
                if title.isEmpty && !extracted.title.isEmpty {
                    title = extracted.title
                }
                if systemImage == nil, let icon = extracted.systemImage {
                    systemImage = icon
                }
            }
        }
        return _ExtractedLabel(title: title, systemImage: systemImage)
    }
}

extension _ModifierView: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        if let provider = content as? any _LabelDescriptorProvider {
            return provider._extractLabel()
        }
        return _ExtractedLabel(title: "", systemImage: nil)
    }
}

extension _EnvironmentModifierView: _LabelDescriptorProvider {
    nonisolated func _extractLabel() -> _ExtractedLabel {
        if let provider = content as? any _LabelDescriptorProvider {
            return provider._extractLabel()
        }
        return _ExtractedLabel(title: "", systemImage: nil)
    }
}

extension _OptionalView: _LabelDescriptorProvider {
    func _extractLabel() -> _ExtractedLabel {
        if let content, let provider = content as? any _LabelDescriptorProvider {
            return provider._extractLabel()
        }
        return _ExtractedLabel(title: "", systemImage: nil)
    }
}

@MainActor
struct _SelectionEntry {
    var title: String
    var systemImage: String?
    var badgeText: String?
    var tag: AnyHashable?
    var hasTabItem: Bool
    var buildView: @MainActor () -> AnyView
    var traits = _TabTraits()
    var isSearchTab = false
    var section: _TabSectionPart?
    /// Its `title` is then the accessibility label, if it has one, or its tag.
    var hasNoText = false
    /// Among all tabs, also those that aren't shown.
    var position = 0
    /// As a row of a list, it can't be selected.
    var isDisabled = false
    /// It is a `Text("")`, and not a view whose name isn't known.
    var isEmptyText = false
    /// What the entry does, if it is a button that can be used.
    var accessibilityActions: [AccessibilityActionEntry] = []
    /// What is in a `Section`, which is one entry here: its rows, one after another.
    var sectionEntries: (@MainActor () -> [_SelectionEntry])?

    /// The entry itself, or for a `Section` those in it, as a `Picker` offers them.
    @MainActor var options: [_SelectionEntry] {
        guard let sectionEntries else { return [self] }
        return sectionEntries().flatMap { $0.options }
    }
}

@MainActor
protocol _SectionEntryProvider {
    func _collectSectionEntries() -> [_SelectionEntry]
}

extension Section: _SectionEntryProvider {
    func _collectSectionEntries() -> [_SelectionEntry] { isExpandedBinding?.wrappedValue == false ? [] : _extractEntries(from: content) }
}

/// Does something at a time, and shows what is in it. Around a `Section`, that is still one.
@MainActor
protocol _SectionWrapper {
    var wrapped: any View { get }
}

extension _TaskModifierView: _SectionWrapper { var wrapped: any View { content } }
extension _OnAppearView: _SectionWrapper { var wrapped: any View { content } }
extension _OnChangeView: _SectionWrapper { var wrapped: any View { content } }

@MainActor
protocol _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry]
}

@MainActor
func _extractEntries<V: View>(from view: V) -> [_SelectionEntry] {
    if let provider = view as? any _SelectionEntryProvider {
        return provider._collectSelectionEntries()
    }
    // A type of the app's that is made of tabs.
    if let tabs = view as? any TabContent { return _extractEntries(from: tabs.body) }
    let label: _ExtractedLabel = if let labelProvider = view as? any _LabelDescriptorProvider {
        labelProvider._extractLabel()
    } else {
        _ExtractedLabel(title: "", systemImage: nil)
    }
    var entry = _SelectionEntry(
        title: label.title,
        systemImage: label.systemImage,
        tag: nil,
        hasTabItem: false,
        buildView: { AnyView(view) }
    )
    entry.hasNoText = label.title.isEmpty
    entry.isEmptyText = entry.hasNoText && view is Text
    if let action = (view as? any _AccessibilityActionProvider)?._accessibilityEntry { entry.accessibilityActions = [action] }
    var inside: any View = view
    while let wrapper = inside as? any _SectionWrapper { inside = wrapper.wrapped }
    if let section = inside as? any _SectionEntryProvider {
        entry.sectionEntries = { section._collectSectionEntries() }
    }
    return [entry]
}

// MARK: - _TaggedView (.tag) & _TabItemView (.tabItem)

public struct _TaggedView<Content: View, TagValue: Hashable>: _BuiltinView, _SelectionEntryProvider, _LabelDescriptorProvider {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) public let content: Content
    nonisolated(unsafe) public let tagValue: TagValue

    nonisolated func _extractLabel() -> _ExtractedLabel {
        if let provider = content as? any _LabelDescriptorProvider {
            return provider._extractLabel()
        }
        return _ExtractedLabel(title: String(describing: tagValue), systemImage: nil)
    }

    func _collectSelectionEntries() -> [_SelectionEntry] {
        var entries = _extractEntries(from: content)
        let boxed = AnyHashable(tagValue)
        for index in entries.indices {
            if entries[index].tag == nil {
                entries[index].tag = boxed
            }
            if entries[index].title.isEmpty, !entries[index].isEmptyText {
                entries[index].title = String(describing: tagValue)
            }
        }
        return entries
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        // One of the rows that can be selected together: the host's list handles its clicks.
        if let index = environment.listOfTags?.index(of: AnyHashable(tagValue)) {
            var rowModifiers = modifiers
            rowModifiers.listRowIndex = index
            rowModifiers.listRowIsSelected = environment.listSelection?.isSelected(AnyHashable(tagValue)) ?? false
            var rowEnvironment = environment
            rowEnvironment.listOfTags = nil
            rowEnvironment.listOfRows = nil
            rowEnvironment.listSelection = nil
            let childID = node.identity.appending(.slot(0))
            let childNode: ViewNode
            if let menu = environment.rowMenu?(AnyHashable(tagValue)) {
                rowEnvironment.rowMenu = nil
                childNode = reconciler.reconcile(
                    view: menu.around(content), existing: node.childrenByIdentity[childID], identity: childID,
                    environment: rowEnvironment, modifiers: rowModifiers, parent: node
                )
            } else {
                childNode = reconciler.reconcile(
                    view: content, existing: node.childrenByIdentity[childID], identity: childID,
                    environment: rowEnvironment, modifiers: rowModifiers, parent: node
                )
            }
            reconciler.replaceChildren(of: node, with: [childNode])
            return
        }
        if let menu = environment.rowMenu?(AnyHashable(tagValue)) {
            var rowEnvironment = environment
            rowEnvironment.rowMenu = nil
            menu.around(self)._reconcile(into: node, reconciler: reconciler, environment: rowEnvironment, modifiers: modifiers)
            return
        }
        // A tagged row of a List(selection:) selects its tag when clicked and shows whether it is
        // selected, as in SwiftUI: it becomes a selectable row (the same widget as a
        // NavigationLink(value:) row), so hosts draw and handle both alike.
        if let list = environment.listSelection {
            var props = WidgetProperties()
            modifiers.applying(to: &props, environment: environment)
            nonisolated(unsafe) let value = AnyHashable(tagValue) // only used on the main actor
            props.isSelected = list.isSelected(value)
            let action: (@MainActor () -> Void)? = (props.isDisabled ?? false) ? nil : { @MainActor in _ = list.select(value) }
            _ = reconciler.upsertWidget(
                on: node,
                descriptor: WidgetDescriptor(kind: .navigationLink, properties: props),
                action: action
            )
            var rowEnvironment = environment
            rowEnvironment.listSelection = nil
            let childID = node.identity.appending(.slot(0))
            let childNode = reconciler.reconcile(
                view: content,
                existing: node.childrenByIdentity[childID],
                identity: childID,
                environment: rowEnvironment,
                modifiers: ModifierContext(),
                parent: node
            )
            reconciler.attachChildren([childNode], to: node)
            return
        }
        let childID = node.identity.appending(.slot(0))
        let childNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[childID],
            identity: childID,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public struct _TabItemView<Content: View, LabelContent: View>: _BuiltinView, _SelectionEntryProvider {
    public typealias Body = Never
    public var body: Never { fatalError() }

    public let content: Content
    public let labelContent: LabelContent

    func _collectSelectionEntries() -> [_SelectionEntry] {
        let extractedLabel: _ExtractedLabel = if let provider = labelContent as? any _LabelDescriptorProvider {
            provider._extractLabel()
        } else {
            _ExtractedLabel(title: "", systemImage: nil)
        }

        // Preserve any inner `.tag(...)` applied before `.tabItem { ... }`.
        var innerTag: AnyHashable?
        if let provider = content as? any _SelectionEntryProvider {
            innerTag = provider._collectSelectionEntries().first?.tag
        }

        let capturedContent = content
        return [
            _SelectionEntry(
                title: extractedLabel.title,
                systemImage: extractedLabel.systemImage,
                tag: innerTag,
                hasTabItem: true,
                buildView: { AnyView(capturedContent) }
            )
        ]
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childID = node.identity.appending(.slot(0))
        let childNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[childID],
            identity: childID,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public extension View {
    nonisolated func tag<V: Hashable>(_ tag: V) -> _TaggedView<Self, V> {
        _TaggedView(content: self, tagValue: tag)
    }

    func tabItem<V: View>(@ViewBuilder _ label: () -> V) -> _TabItemView<Self, V> {
        _TabItemView(content: self, labelContent: label())
    }
}

// MARK: - Structural Provider Conformances

extension EmptyView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] { [] }
}

extension TupleView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        var result: [_SelectionEntry] = []
        for child in repeat each value {
            result.append(contentsOf: _extractEntries(from: child))
        }
        return result
    }
}

extension _OnDeleteModifierView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] { _extractEntries(from: content) }
}

extension _OnMoveModifierView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] { _extractEntries(from: content) }
}

extension Group: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        _extractEntries(from: content)
    }
}

extension _OptionalView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        guard let content else { return [] }
        return _extractEntries(from: content)
    }
}

extension _ConditionalView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        switch self {
        case .first(let content):
            return _extractEntries(from: content)
        case .second(let content):
            return _extractEntries(from: content)
        }
    }
}

extension _ModifierView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        let modTransform = transform
        var probe = ModifierContext()
        probe.listRowIndex = 0
        modTransform(&probe)
        let probedBadge = probe.badgeText
        return _extractEntries(from: content).map { entry in
            var updated = entry
            if let probedBadge {
                updated.badgeText = probedBadge
            }
            if entry.hasNoText, let label = probe.accessibilityLabel { updated.title = label }
            if probe.isDisabled == true {
                updated.accessibilityActions = []
                updated.isDisabled = true
            }
            if probe.listRowIndex == nil { updated.isDisabled = true } // .selectionDisabled
            let innerBuild = entry.buildView
            updated.buildView = {
                AnyView(_ModifierView<AnyView>(content: innerBuild(), transform: modTransform))
            }
            return updated
        }
    }
}

extension _EnvironmentModifierView: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        let envTransform = transform
        let scheme = preferredScheme
        let pure = isPureSetter
        var probe = EnvironmentValues()
        envTransform(&probe)
        let isEnabled = probe.isEnabled
        return _extractEntries(from: content).map { entry in
            var updated = entry
            if !isEnabled {
                updated.accessibilityActions = []
                updated.isDisabled = true
            }
            let innerBuild = entry.buildView
            updated.buildView = {
                AnyView(_EnvironmentModifierView<AnyView>(
                    content: innerBuild(),
                    transform: envTransform,
                    preferredScheme: scheme,
                    isPureSetter: pure
                ))
            }
            return updated
        }
    }
}

extension ForEach: _SelectionEntryProvider {
    func _collectSelectionEntries() -> [_SelectionEntry] {
        var result: [_SelectionEntry] = []
        result.reserveCapacity(data.count)
        for element in data {
            let itemView = content(element)
            var entries = _extractEntries(from: itemView)
            let implicitTag = AnyHashable(idProvider(element))
            for index in entries.indices {
                if entries[index].tag == nil {
                    entries[index].tag = implicitTag
                }
            }
            result.append(contentsOf: entries)
        }
        return result
    }
}

// MARK: - Interactive TabView

/// A `ViewBuilder` in which a `Tab`'s value has the type of the selection, so that it can be written
/// `.home`. Views with a `.tag` are taken too.
@resultBuilder
public enum TabContentBuilder<TabValue: Hashable> {
    public static func buildExpression<Content: View, LabelView: View>(
        _ tab: Tab<TabValue, Content, LabelView>
    ) -> Tab<TabValue, Content, LabelView> { tab }

    /// A section or a type of the app's own, whose tabs have values of this type too.
    public static func buildExpression<Content: TabContent>(_ content: Content) -> Content where Content.TabValue == TabValue { content }

    @_disfavoredOverload
    public static func buildExpression<Content: View>(_ content: Content) -> Content { content }

    public static func buildBlock() -> EmptyView { EmptyView() }
    public static func buildBlock<Content: View>(_ content: Content) -> Content { content }

    public static func buildBlock<each Content: View>(_ content: repeat each Content) -> TupleView<repeat each Content> {
        TupleView(repeat each content)
    }

    public static func buildOptional<Content: View>(_ content: Content?) -> _OptionalView<Content> { _OptionalView(content) }

    public static func buildEither<TrueContent: View, FalseContent: View>(
        first content: TrueContent
    ) -> _ConditionalView<TrueContent, FalseContent> { .first(content) }

    public static func buildEither<TrueContent: View, FalseContent: View>(
        second content: FalseContent
    ) -> _ConditionalView<TrueContent, FalseContent> { .second(content) }

    public static func buildLimitedAvailability<Content: View>(_ content: Content) -> Content { content }

    public static func buildFinalResult<Content: View>(_ content: Content) -> _TabGroup<TabValue, Content> { _TabGroup(content) }
}

public struct TabView<SelectionValue: Hashable, Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    private let selection: Binding<SelectionValue>?
    nonisolated(unsafe) public let content: Content

    nonisolated public init(
        selection: Binding<SelectionValue>?,
        @TabContentBuilder<SelectionValue> content: () -> Content
    ) {
        self.selection = selection
        self.content = content()
    }

    nonisolated public init(@ViewBuilder content: () -> Content) where SelectionValue == Int {
        self.selection = nil
        self.content = content()
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var entries = _extractEntries(from: content)
        for index in entries.indices { entries[index].position = index }
        let isPages = modifiers.tabViewStyleName == "page"
        let usesTabbedSelection = selection != nil || isPages || entries.contains(where: \.hasTabItem)

        guard usesTabbedSelection, !entries.isEmpty else {
            node.presentedChildren = nil
            var props = WidgetProperties()
            modifiers.applying(to: &props, environment: environment)
            _ = reconciler.upsertWidget(
                on: node,
                descriptor: WidgetDescriptor(kind: .tabView, properties: props)
            )
            let childIdentity = node.identity.appending(.slot(0))
            let childNode = reconciler.reconcile(
                view: content,
                existing: node.childrenByIdentity[childIdentity],
                identity: childIdentity,
                environment: environment,
                modifiers: ModifierContext(),
                parent: node
            )
            reconciler.attachChildren([childNode], to: node)
            return
        }

        var props = WidgetProperties()
        modifiers.applying(to: &props, environment: environment)
        // Only where there surely is no sidebar do tabs that belong in one go away.
        if !isPages, props.tabViewStyleName != "tabBarOnly" {
            switch environment.tabDetails.defaultPlacement {
            case .tabBar: props.tabViewStyleName = "tabBarOnly"
            case .sidebar: props.prefersTabSidebar = true
            default: break
            }
        }
        props.tabBarMinimizes = isPages ? nil : environment.tabDetails.minimizes
        let isTabBar = props.tabViewStyleName == "tabBarOnly" || environment.horizontalSizeClass == .compact
        let customization = environment.tabViewCustomization?.wrappedValue
        let all = isPages || isTabBar ? entries : _TabEditing.ordered(entries, customization)
        let shown = all.filter { $0.traits.isVisible(in: isTabBar ? .tabBar : .sidebar, customization: customization) }
        entries = shown.isEmpty ? all : shown
        if isPages {
            // A single page has no dot unless the app says so.
            if props.pageDots != "always", entries.count < 2 { props.pageDots = "never" }
            if props.pageDots != "never" { props.pageDots = environment.pageDotsHaveBackground ? "background" : "always" }
        }

        // Unmanaged tab index storage when `selection:` is nil
        let internalIndexBacking: StateBacking<Int>
        if let existing = node.stateBackings[0] as? StateBacking<Int> {
            internalIndexBacking = existing
        } else {
            let created = StateBacking<Int>(initialValue: 0)
            created.onDidSet = { [weak node] in
                node?.markDirty()
            }
            node.stateBackings[0] = created
            internalIndexBacking = created
        }

        let activeIndex: Int
        if let selection {
            let target = AnyHashable(selection.wrappedValue)
            activeIndex = entries.firstIndex(where: { $0.tag == target }) ?? 0
        } else {
            // Kept as the place among all tabs, so the same one stays when others are hidden or moved.
            activeIndex = entries.firstIndex { $0.position == internalIndexBacking.value } ?? 0
        }

        props.options = entries.enumerated().map { idx, entry in
            entry.title.isEmpty ? "Tab \(idx + 1)" : entry.title
        }
        props.tabIcons = entries.map { $0.systemImage ?? "" }
        let extractedBadges = entries.map { $0.badgeText ?? "" }
        if extractedBadges.contains(where: { !$0.isEmpty }) {
            props.tabBadges = extractedBadges
        }
        props.selectedIndex = activeIndex
        var parts = isPages || isTabBar ? [] : _sidebarParts(
            of: entries, all: all, environment.tabDetails, environment.tabViewCustomization, properties: &props
        )
        if !isPages {
            for (index, entry) in entries.enumerated() { if let drop = entry.traits.drop { parts.append((name: "drop:\(index)", view: drop())) } }
        }
        let selectionBinding = selection
        let select: @MainActor (Int) -> Void = { newIndex in
            guard newIndex >= 0 && newIndex < entries.count else { return }
            if let selectionBinding {
                if let typedTag = entries[newIndex].tag?.base as? SelectionValue {
                    selectionBinding.wrappedValue = typedTag
                }
            } else {
                internalIndexBacking.set(entries[newIndex].position)
            }
        }
        // A tab that something can be dropped on doesn't open by itself.
        if !isPages, environment.springLoadingBehavior == .enabled {
            for (index, entry) in entries.enumerated() where entry.traits.drop == nil {
                parts.append((name: "drop:\(index)", view: AnyView(Button("") { select(index) })))
            }
        }
        if !parts.isEmpty { props.tabParts = parts.map(\.name) }

        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .tabView, properties: props),
            selectionChanged: select
        )

        // Tabs are built when first shown and then stay mounted, so each keeps its state (its
        // navigation path, what was typed) while another one shows.
        let tabIDs = entries.map { entry in
            let key = entry.tag.map { "tab-\($0.hashValue)-\(entry.position)" } ?? "tab-\(entry.position)"
            return node.identity.appending(.explicit(_AnyHashableSendable(key)))
        }
        let selectedEntry = entries[activeIndex]
        let activeID = tabIDs[activeIndex]
        var switchedFromPreviousTab = false
        if let shown = node.presentedChildren?.first, shown.identity != activeID {
            _NavigationPages.cover(shown)
            shown.isInactiveTabRoot = true
            switchedFromPreviousTab = true
        }
        var pageEnvironment = environment
        pageEnvironment.startEditMode(of: activeID, in: node)
        let accessory = environment.tabAccessory
        if accessory != nil { pageEnvironment.tabAccessory = nil }
        if !environment.tabDetails.isEmpty { pageEnvironment.tabDetails = _TabDetails() }
        let nextPlacement: TabBarPlacement = isPages ? .pageIndicator : _tabBarPlacement(isTabBar: isTabBar)
        if pageEnvironment.tabBarPlacement != nextPlacement { pageEnvironment.tabBarPlacement = nextPlacement }
        let nextSidebarAvailable = !isPages && !isTabBar
        if pageEnvironment.isTabViewSidebarAvailable != nextSidebarAvailable {
            pageEnvironment.isTabViewSidebarAvailable = nextSidebarAvailable
        }
        let searching = node.stateBackings[110] as? StateBacking<_SearchTabVisits> ?? StateBacking(initialValue: _SearchTabVisits())
        node.stateBackings[110] = searching
        let nextSearchActivation = searching.value.show(
            tab: activeIndex, activates: selectedEntry.isSearchTab && environment.tabDetails.searchActivation == .searchTabSelection
        )
        if pageEnvironment.searchActivation != nextSearchActivation {
            pageEnvironment.searchActivation = nextSearchActivation
        }
        let pageCache: _TabPageCache
        if let existingCache = node.stateBackings[191] as? _TabPageCache {
            pageCache = existingCache
        } else {
            let created = _TabPageCache()
            node.stateBackings[191] = created
            pageCache = created
        }
        let pageView = reconciler.tracked(node) { () -> AnyView in
            let page = selectedEntry.buildView()
            return accessory.map { AnyView(_TabPage(page: page, accessory: $0)) } ?? page
        }
        let existingActive = node.childrenByIdentity[activeID]
        if let existingActive {
            existingActive.isInactiveTabRoot = false
            reconciler.resumeDeferredDirtyNodes(from: existingActive)
            existingActive.keep(ifSame: &pageEnvironment)
        }
        let activeNode: ViewNode
        if let existingActive,
           let cachedView = pageCache.views[activeID],
           reconciler.isUnchanged(existingActive, in: pageEnvironment, with: ModifierContext()),
           SameInputs.areSame(pageView, cachedView) {
            activeNode = existingActive
        } else {
            activeNode = reconciler.reconcile(
                view: pageView,
                existing: existingActive,
                identity: activeID,
                environment: pageEnvironment,
                modifiers: ModifierContext(),
                parent: node
            )
            pageCache.views[activeID] = pageView
        }
        activeNode.isInactiveTabRoot = false
        if switchedFromPreviousTab {
            _NavigationPages.uncover(activeNode)
        }
        var partEnvironment = environment
        if accessory != nil { partEnvironment.tabAccessory = nil }
        if !environment.tabDetails.isEmpty { partEnvironment.tabDetails = _TabDetails() }
        if partEnvironment.tabBarPlacement != .sidebar { partEnvironment.tabBarPlacement = .sidebar }
        let partNodes = parts.map { part in
            let id = node.identity.appending(.explicit(_AnyHashableSendable("part-\(part.name)")))
            return reconciler.reconcile(
                view: part.view, existing: node.childrenByIdentity[id], identity: id,
                environment: partEnvironment, modifiers: ModifierContext(), parent: node
            )
        }
        let tabIDSet = Set(tabIDs)
        if pageCache.views.count > tabIDSet.count {
            pageCache.views = pageCache.views.filter { tabIDSet.contains($0.key) }
        }
        let others = node.children.filter { $0.identity != activeID && tabIDSet.contains($0.identity) }
        for other in others { other.isInactiveTabRoot = true }
        node.presentedChildren = [activeNode] + partNodes
        reconciler.attachChildren(others + [activeNode] + partNodes, to: node)
    }
}

@MainActor
private final class _TabPageCache {
    var views: [ViewIdentity: AnyView] = [:]
}

// MARK: - Interactive @ViewBuilder Picker

public struct Picker<SelectionValue: Hashable, Content: View>: _ControlView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    public let title: String
    nonisolated(unsafe) private let explicitOptions: [(label: String, value: SelectionValue)]?
    nonisolated(unsafe) private let content: Content?
    private let selection: Binding<SelectionValue>
    /// The values of several things, which it sets all.
    private var several: [Binding<SelectionValue>]?

    nonisolated init(_ title: String, several: [Binding<SelectionValue>], content: Content) {
        self.title = title
        self.explicitOptions = nil
        self.content = content
        // Never read if there are none.
        self.selection = several.first ?? Binding(get: { fatalError("a picker of nothing") }, set: { _ in })
        self.several = several
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.explicitOptions = nil
        self.content = content()
        self.selection = selection
    }

    nonisolated public init<LabelView: View>(
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content,
        @ViewBuilder label: () -> LabelView
    ) {
        let labelView = label()
        if let provider = labelView as? any _LabelDescriptorProvider {
            self.title = provider._extractLabel().title
        } else {
            self.title = ""
        }
        self.explicitOptions = nil
        self.content = content()
        self.selection = selection
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        selection: Binding<SelectionValue>,
        options: [(label: String, value: SelectionValue)]
    ) where Content == EmptyView {
        self.title = title
        self.explicitOptions = options
        self.content = nil
        self.selection = selection
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let style = modifiers.pickerStyleName ?? environment.inheritedStyles.pickerStyleName ?? "automatic"
        if _LabeledFields.showsTitle(
            style == "automatic" || style == "menu" ? title : nil, before: self, isPicker: true,
            on: node, reconciler: reconciler, environment: environment, modifiers: modifiers
        ) { return }
        let resolvedOptions: [(label: String, picture: String?, value: SelectionValue)]
        if let explicitOptions {
            resolvedOptions = explicitOptions.map { ($0.label, nil, $0.value) }
        } else if let content {
            let entries = _extractEntries(from: content).flatMap { $0.options }
            resolvedOptions = entries.compactMap { entry in
                if let typed = entry.tag?.base as? SelectionValue {
                    let label = entry.title.isEmpty && !entry.isEmptyText ? String(describing: typed) : entry.title
                    // A symbol without an icon would only show a placeholder.
                    let picture = entry.hasNoText ? entry.systemImage.flatMap { SemanticSymbol.isKnown($0) ? $0 : nil } : nil
                    return (label, picture, typed)
                }
                if SelectionValue.self == String.self, let labelAsValue = entry.title as? SelectionValue {
                    return (entry.title, nil, labelAsValue)
                }
                return nil
            }
        } else {
            resolvedOptions = []
        }

        var props = WidgetProperties()
        props.title = title
        props.options = resolvedOptions.map(\.label)
        if resolvedOptions.contains(where: { $0.picture != nil }) { props.tabIcons = resolvedOptions.map { $0.picture ?? "" } }
        let values = (several ?? [selection]).map(\.wrappedValue)
        if let first = values.first, values.allSatisfy({ $0 == first }) {
            props.selectedIndex = resolvedOptions.firstIndex(where: { $0.value == first })
        }
        modifiers.applying(to: &props, environment: environment)

        let bindings = several ?? [selection]
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .picker, properties: props),
            selectionChanged: { idx in
                if idx >= 0 && idx < resolvedOptions.count {
                    for binding in bindings { binding.wrappedValue = resolvedOptions[idx].value }
                }
            }
        )
    }
}

// MARK: - SwiftUI iOS 18 Tab, TabRole & TabSection

public struct TabRole: Equatable, Hashable, Sendable {
    public let rawValue: String
    nonisolated public init(_ rawValue: String) { self.rawValue = rawValue }

    nonisolated public static let search = TabRole("search")
    /// Apple's tab bar sets it apart. Others show it as any tab.
    nonisolated public static let prominent = TabRole("prominent")
}

/// SwiftUI iOS 18 declarative tab content (`Tab("Home", systemImage: "house") { ... }`,
/// `Tab("Home", systemImage: "house", value: AppTab.home) { ... }`, `Tab(role: .search) { ... }`).
/// Conforms to `_SelectionEntryProvider` so `TabView` renders it directly as a native tab
/// across Android Compose Material 3, WinUI 3, and GTK4/libadwaita.
public struct Tab<Value: Hashable, Content: View, LabelView: View>: _BuiltinView, _SelectionEntryProvider, _HasTabTraits {
    public typealias Body = Never
    public var body: Never { fatalError() }

    public let title: String
    public let systemImage: String?
    public let role: TabRole?
    nonisolated(unsafe) public let value: Value?
    nonisolated(unsafe) public let content: Content
    nonisolated(unsafe) public let customLabel: LabelView?
    public let badgeText: String?
    nonisolated var traits = _TabTraits()

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        systemImage: String,
        value: Value,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where LabelView == DefaultTabLabel {
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.value = value
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        systemImage: String,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where Value == Never, LabelView == DefaultTabLabel {
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.value = nil
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        image: String,
        value: Value,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where LabelView == DefaultTabLabel {
        self.title = title
        self.systemImage = image
        self.role = role
        self.value = value
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    @_disfavoredOverload
    nonisolated public init(
        _ title: String,
        image: String,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where Value == Never, LabelView == DefaultTabLabel {
        self.title = title
        self.systemImage = image
        self.role = role
        self.value = nil
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    nonisolated public init(
        value: Value,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder label: () -> LabelView
    ) {
        let builtLabel = label()
        let extracted: _ExtractedLabel = if let provider = builtLabel as? any _LabelDescriptorProvider {
            provider._extractLabel()
        } else {
            _ExtractedLabel(title: role == .search ? "Search" : "", systemImage: role == .search ? "magnifyingglass" : nil)
        }
        self.title = extracted.title
        self.systemImage = extracted.systemImage
        self.role = role
        self.value = value
        self.content = content()
        self.customLabel = builtLabel
        self.badgeText = nil
    }

    nonisolated public init(
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder label: () -> LabelView
    ) where Value == Never {
        let builtLabel = label()
        let extracted: _ExtractedLabel = if let provider = builtLabel as? any _LabelDescriptorProvider {
            provider._extractLabel()
        } else {
            _ExtractedLabel(title: role == .search ? "Search" : "", systemImage: role == .search ? "magnifyingglass" : nil)
        }
        self.title = extracted.title
        self.systemImage = extracted.systemImage
        self.role = role
        self.value = nil
        self.content = content()
        self.customLabel = builtLabel
        self.badgeText = nil
    }

    nonisolated public init(
        value: Value,
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where LabelView == DefaultTabLabel {
        self.title = role == .search ? "Search" : role?.rawValue.capitalized ?? ""
        self.systemImage = role == .search ? "magnifyingglass" : nil
        self.role = role
        self.value = value
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    nonisolated public init(
        role: TabRole? = nil,
        @ViewBuilder content: () -> Content
    ) where Value == Never, LabelView == DefaultTabLabel {
        self.title = role == .search ? "Search" : role?.rawValue.capitalized ?? ""
        self.systemImage = role == .search ? "magnifyingglass" : nil
        self.role = role
        self.value = nil
        self.content = content()
        self.customLabel = nil
        self.badgeText = nil
    }

    nonisolated private init(
        title: String,
        systemImage: String?,
        role: TabRole?,
        value: Value?,
        content: Content,
        customLabel: LabelView?,
        badgeText: String?
    ) {
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.value = value
        self.content = content
        self.customLabel = customLabel
        self.badgeText = badgeText
    }

    @_disfavoredOverload
    nonisolated public func badge(_ label: String?) -> Tab<Value, Content, LabelView> {
        var tab = Tab(
            title: title,
            systemImage: systemImage,
            role: role,
            value: value,
            content: content,
            customLabel: customLabel,
            badgeText: label
        )
        tab.traits = traits
        return tab
    }

    nonisolated public func badge(_ count: Int) -> Tab<Value, Content, LabelView> {
        badge(count > 0 ? "\(count)" : nil)
    }

    nonisolated public func badge(_ label: Text?) -> Tab<Value, Content, LabelView> {
        badge(label?.content)
    }

    func _collectSelectionEntries() -> [_SelectionEntry] {
        let boxedTag: AnyHashable? = if let value { AnyHashable(value) } else { nil }
        let builtContent = content
        return [
            _SelectionEntry(
                title: title,
                systemImage: systemImage,
                badgeText: badgeText,
                tag: boxedTag,
                hasTabItem: true,
                buildView: { AnyView(builtContent) },
                traits: traits,
                isSearchTab: role == .search
            )
        ]
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childID = node.identity.appending(.slot(0))
        let childNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[childID],
            identity: childID,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public struct TabSection<Header: View, Content: View, Footer: View, SelectionValue: Hashable>: _BuiltinView, _SelectionEntryProvider, _HasTabTraits {
    public typealias Body = Never
    public var body: Never { fatalError() }

    public let title: String?
    nonisolated(unsafe) public let content: Content
    nonisolated(unsafe) var actions: AnyView?
    nonisolated var traits = _TabTraits()

    nonisolated private init(title: String?, content: Content) {
        self.title = title
        self.content = content
    }

    func _collectSelectionEntries() -> [_SelectionEntry] {
        let section = _TabSectionPart(title: title ?? "", actions: actions, customizationID: traits.customizationID, isFixed: traits.isFixedInSidebar)
        return _extractEntries(from: content).map { entry in
            var entry = entry
            entry.traits = traits.applied(to: entry.traits)
            entry.section = section
            return entry
        }
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childID = node.identity.appending(.slot(0))
        let childNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[childID],
            identity: childID,
            environment: environment,
            modifiers: modifiers,
            parent: node
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

extension TabSection where Content: TabContent, SelectionValue == Content.TabValue {
    nonisolated public init(
        @TabContentBuilder<SelectionValue> content: () -> Content, @ViewBuilder header: () -> Header
    ) where Footer == EmptyView {
        let header = header() as? any _LabelDescriptorProvider
        self.init(title: header?._extractLabel().title, content: content())
    }

    nonisolated public init(@TabContentBuilder<SelectionValue> content: () -> Content) where Header == EmptyView, Footer == EmptyView {
        self.init(title: nil, content: content())
    }

    @_disfavoredOverload
    nonisolated public init<S: StringProtocol>(_ title: S, @TabContentBuilder<SelectionValue> content: () -> Content)
    where Header == Text, Footer == EmptyView {
        self.init(title: String(title), content: content())
    }

    nonisolated public init(_ titleKey: LocalizedStringKey, @TabContentBuilder<SelectionValue> content: () -> Content)
    where Header == Text, Footer == EmptyView {
        self.init(title: Text(titleKey).content, content: content())
    }

    @_disfavoredOverload
    nonisolated public init(_ titleResource: LocalizedStringResource, @TabContentBuilder<SelectionValue> content: () -> Content)
    where Header == Text, Footer == EmptyView {
        self.init(title: String(localized: titleResource), content: content())
    }
}

extension TabSection: TabContent where Content: TabContent, SelectionValue == Content.TabValue {
    public typealias TabValue = SelectionValue
}

/// The section tabs are in, the same object for all of them.
@MainActor
final class _TabSectionPart {
    let title: String
    let actions: AnyView?
    let customizationID: String?
    /// People can't change the order of its tabs.
    let isFixed: Bool

    init(title: String, actions: AnyView?, customizationID: String?, isFixed: Bool) {
        self.title = title
        self.actions = actions
        self.customizationID = customizationID
        self.isFixed = isFixed
    }
}
