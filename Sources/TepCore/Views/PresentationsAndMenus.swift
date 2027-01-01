// Interactive SwiftUI-compatible presentations and menus:
// .sheet(isPresented:), .sheet(item:), .popover(isPresented:/item:),
// interactive .alert (with action buttons & message), .confirmationDialog, and .contextMenu.

public enum Visibility: String, CaseIterable, Equatable, Hashable, Sendable {
    case automatic
    case visible
    case hidden
}

// MARK: - Sheet (Bool & Identifiable Item)

public struct _SheetPresentationView<Content: View, SheetContent: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let isPresented: Binding<Bool>
    let onDismiss: (@MainActor () -> Void)?
    let sheetContent: @MainActor () -> SheetContent
    var coversWindow = false

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let nowPresented = isPresented.wrappedValue
        let wasPresented = (node.previousObservedValue as? Bool) ?? false
        node.previousObservedValue = nowPresented
        let dismissGuard = node.dismissGuard(isPresented: nowPresented, in: reconciler)

        var props = WidgetProperties()
        props.isPresented = nowPresented
        if coversWindow { props.coversWindow = true }
        if dismissGuard.hasQuestions { props.confirmsDismissal = true }
        var sheetEnv = environment
        props.preferredColorScheme = node.presentedColorScheme(&sheetEnv)?.rawValue
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .sheet, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which asks any dismissalConfirmationDialog first.
            action: { [isPresented, dismissGuard] in dismissGuard.dismiss { isPresented.wrappedValue = false } }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if nowPresented {
            let binding = isPresented
            sheetEnv.enterPresentation()
            sheetEnv.sheetDismissGuard = dismissGuard
            sheetEnv.dismiss = node.cachedDismiss {
                binding.wrappedValue = false
            }
            let sheetID = node.identity.appending(.slot(1))
            sheetEnv.startEditMode(of: sheetID, in: node)
            let sheetNode = reconciler.reconcile(
                view: reconciler.tracked(node) { sheetContent() },
                existing: node.childrenByIdentity[sheetID],
                identity: sheetID,
                environment: sheetEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(sheetNode)
        } else if wasPresented {
            onDismiss?()
        }

        reconciler.attachChildren(children, to: node)
    }
}

public struct _SheetItemPresentationView<Content: View, Item: Identifiable, SheetContent: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let item: Binding<Item?>
    let onDismiss: (@MainActor () -> Void)?
    let sheetContent: @MainActor (Item) -> SheetContent
    var coversWindow = false

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let currentItem = item.wrappedValue
        let wasPresented = (node.previousObservedValue as? Bool) ?? false
        let nowPresented = currentItem != nil
        node.previousObservedValue = nowPresented
        let dismissGuard = node.dismissGuard(isPresented: nowPresented, in: reconciler)

        var props = WidgetProperties()
        props.isPresented = nowPresented
        if coversWindow { props.coversWindow = true }
        if dismissGuard.hasQuestions { props.confirmsDismissal = true }
        var sheetEnv = environment
        props.preferredColorScheme = node.presentedColorScheme(&sheetEnv)?.rawValue
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .sheet, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which asks any dismissalConfirmationDialog first.
            action: { [item, dismissGuard] in dismissGuard.dismiss { item.wrappedValue = nil } }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if let currentItem {
            let binding = item
            sheetEnv.enterPresentation()
            sheetEnv.sheetDismissGuard = dismissGuard
            sheetEnv.dismiss = node.cachedDismiss {
                binding.wrappedValue = nil
            }
            let sheetID = node.identity.appending(.explicit(_AnyHashableSendable(currentItem.id)))
            sheetEnv.startEditMode(of: sheetID, in: node)
            let sheetNode = reconciler.reconcile(
                view: reconciler.tracked(node) { sheetContent(currentItem) },
                existing: node.childrenByIdentity[sheetID],
                identity: sheetID,
                environment: sheetEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(sheetNode)
        } else if wasPresented {
            onDismiss?()
        }

        reconciler.attachChildren(children, to: node)
    }
}

// MARK: - Popover (Bool & Identifiable Item)

public struct _PopoverPresentationView<Content: View, PopoverContent: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let isPresented: Binding<Bool>
    /// Suggestions for the text field in `content`: right under it, as wide as it, and it keeps the focus.
    var isSuggestions = false
    let popoverContent: @MainActor () -> PopoverContent

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let nowPresented = isPresented.wrappedValue
        var props = WidgetProperties()
        props.isPresented = nowPresented
        modifiers.applying(to: &props, environment: environment)
        if isSuggestions { props.textFieldStyleName = "suggestions" }
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .popover, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which turns it off as SwiftUI does.
            action: { [isPresented] in isPresented.wrappedValue = false }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if nowPresented {
            var popEnv = environment
            let binding = isPresented
            popEnv.enterPresentation()
            popEnv.colorSchemeWishes = nil
            popEnv.dismiss = node.cachedDismiss {
                binding.wrappedValue = false
            }
            let popID = node.identity.appending(.slot(1))
            popEnv.startEditMode(of: popID, in: node)
            let popNode = reconciler.reconcile(
                view: reconciler.tracked(node) { popoverContent() },
                existing: node.childrenByIdentity[popID],
                identity: popID,
                environment: popEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(popNode)
        }

        reconciler.attachChildren(children, to: node)
    }
}

public struct _PopoverItemPresentationView<Content: View, Item: Identifiable, PopoverContent: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let item: Binding<Item?>
    let popoverContent: @MainActor (Item) -> PopoverContent

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let currentItem = item.wrappedValue
        var props = WidgetProperties()
        props.isPresented = currentItem != nil
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .popover, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which turns it off as SwiftUI does.
            action: { [item] in item.wrappedValue = nil }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if let currentItem {
            var popEnv = environment
            let binding = item
            popEnv.enterPresentation()
            popEnv.colorSchemeWishes = nil
            popEnv.dismiss = node.cachedDismiss {
                binding.wrappedValue = nil
            }
            let popID = node.identity.appending(.explicit(_AnyHashableSendable(currentItem.id)))
            popEnv.startEditMode(of: popID, in: node)
            let popNode = reconciler.reconcile(
                view: reconciler.tracked(node) { popoverContent(currentItem) },
                existing: node.childrenByIdentity[popID],
                identity: popID,
                environment: popEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(popNode)
        }

        reconciler.attachChildren(children, to: node)
    }
}

// MARK: - Interactive Alert & ConfirmationDialog

public struct _AlertPresentationView<Content: View, Actions: View, Message: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let title: String
    let messageText: String?
    let isPresented: Binding<Bool>
    let actions: @MainActor () -> Actions
    let message: @MainActor () -> Message
    /// For an alert of the app, which the views in it know nothing of.
    var isCritical: Bool?

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let nowPresented = isPresented.wrappedValue
        var resolvedMessage = messageText
        let messageView: Message? = nowPresented ? reconciler.tracked(node) { message() } : nil
        if resolvedMessage == nil, let provider = messageView as? any _LabelDescriptorProvider {
            let extracted = provider._extractLabel().title
            if !extracted.isEmpty {
                resolvedMessage = extracted
            }
        }

        var props = WidgetProperties()
        props.isPresented = nowPresented
        props.alertTitle = title
        props.alertMessage = resolvedMessage
        let options = isCritical.map { _DialogOptions(severity: $0 ? .critical : .automatic) } ?? environment.dialogOptions
        if nowPresented { props.systemImage = options.symbolName }
        if isCritical != nil { props.isAboveSheets = true }
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .alert, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which turns it off as SwiftUI does.
            action: { [isPresented] in isPresented.wrappedValue = false }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if nowPresented {
            var alertEnv = environment
            let binding = isPresented
            alertEnv.enterPresentation()
            alertEnv.dismiss = node.cachedDismiss { binding.wrappedValue = false }
            alertEnv.autoDismissOnButtonAction = node.cachedAutoDismiss { binding.wrappedValue = false }
            alertEnv.dialogOptions = _DialogOptions()

            let actionsID = node.identity.appending(.slot(1))
            let actionsNode = reconciler.reconcile(
                view: reconciler.tracked(node) { actions() },
                existing: node.childrenByIdentity[actionsID],
                identity: actionsID,
                environment: alertEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(actionsNode)

            if let messageView {
                let messageID = node.identity.appending(.slot(2))
                let messageNode = reconciler.reconcile(
                    view: messageView,
                    existing: node.childrenByIdentity[messageID],
                    identity: messageID,
                    environment: alertEnv,
                    modifiers: ModifierContext(),
                    parent: node
                )
                children.append(messageNode)
            }
            if options.hasExtras {
                let toggleID = node.identity.appending(.slot(3))
                var toggleEnv = alertEnv
                toggleEnv.autoDismissOnButtonAction = nil
                children.append(reconciler.reconcile(
                    view: options.extras,
                    existing: node.childrenByIdentity[toggleID],
                    identity: toggleID,
                    environment: toggleEnv,
                    modifiers: ModifierContext(),
                    parent: node
                ))
            }
        }

        reconciler.attachChildren(children, to: node)
    }
}

public struct _ConfirmationDialogPresentationView<Content: View, Actions: View, Message: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let title: String
    let titleVisibility: Visibility
    let isPresented: Binding<Bool>
    let actions: @MainActor () -> Actions
    let message: @MainActor () -> Message

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let nowPresented = isPresented.wrappedValue
        var resolvedMessage: String?
        let messageView: Message? = nowPresented ? reconciler.tracked(node) { message() } : nil
        if let provider = messageView as? any _LabelDescriptorProvider {
            let extracted = provider._extractLabel().title
            if !extracted.isEmpty {
                resolvedMessage = extracted
            }
        }

        var props = WidgetProperties()
        props.isPresented = nowPresented
        props.alertTitle = titleVisibility == .hidden ? nil : title
        props.alertMessage = resolvedMessage
        let options = environment.dialogOptions
        if nowPresented { props.systemImage = options.symbolName }
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .confirmationDialog, properties: props),
            // A native dismissal (Escape, click outside, swipe down) clicks the
            // presentation itself, which turns it off as SwiftUI does.
            action: { [isPresented] in isPresented.wrappedValue = false }
        )

        var children: [ViewNode] = []
        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node,
            storedIn: Self.self
        )
        children.append(baseNode)

        if nowPresented {
            var dialogEnv = environment
            let binding = isPresented
            dialogEnv.enterPresentation()
            dialogEnv.dismiss = node.cachedDismiss { binding.wrappedValue = false }
            dialogEnv.autoDismissOnButtonAction = node.cachedAutoDismiss { binding.wrappedValue = false }
            dialogEnv.dialogOptions = _DialogOptions()

            let actionsID = node.identity.appending(.slot(1))
            let actionsNode = reconciler.reconcile(
                view: reconciler.tracked(node) { actions() },
                existing: node.childrenByIdentity[actionsID],
                identity: actionsID,
                environment: dialogEnv,
                modifiers: ModifierContext(),
                parent: node
            )
            children.append(actionsNode)

            if let messageView {
                let messageID = node.identity.appending(.slot(2))
                let messageNode = reconciler.reconcile(
                    view: messageView,
                    existing: node.childrenByIdentity[messageID],
                    identity: messageID,
                    environment: dialogEnv,
                    modifiers: ModifierContext(),
                    parent: node
                )
                children.append(messageNode)
            }
            if options.hasExtras {
                let toggleID = node.identity.appending(.slot(3))
                var toggleEnv = dialogEnv
                toggleEnv.autoDismissOnButtonAction = nil
                children.append(reconciler.reconcile(
                    view: options.extras,
                    existing: node.childrenByIdentity[toggleID],
                    identity: toggleID,
                    environment: toggleEnv,
                    modifiers: ModifierContext(),
                    parent: node
                ))
            }
        }

        reconciler.attachChildren(children, to: node)
    }
}

// MARK: - Context Menu

public struct _ContextMenuPresentationView<Content: View, MenuItems: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    let content: Content
    let menuItems: MenuItems
    var primaryAction: (@MainActor () -> Void)?

    /// What a list reads from its row, which with a menu is this widget and not the one in it.
    private struct RowLook: Equatable {
        var insets: EdgeInsets?
        var background: _ColorValue?
        var badge: String?
        var hidesAbove: Bool?
        var hidesBelow: Bool?
        var tintAbove: _ColorValue?
        var tintBelow: _ColorValue?
        /// Of a tagged row, whose tag goes before the id that the menu's own number may stand for.
        var rowIndex: Int?

        init() {}

        @MainActor init(of row: ViewNode) {
            let widgets = row.collectWidgetNodes()
            guard widgets.count == 1, let look = widgets[0].lastDescriptor?.properties else { return }
            insets = look.listRowInsets
            background = look.listRowBackground
            badge = look.badgeText
            hidesAbove = look.hidesSeparatorAbove
            hidesBelow = look.hidesSeparatorBelow
            tintAbove = look.separatorTintAbove
            tintBelow = look.separatorTintBelow
            rowIndex = look.listRowIndex
        }

        func fill(_ props: inout WidgetProperties) {
            if props.listRowInsets == nil { props.listRowInsets = insets }
            if props.listRowBackground == nil { props.listRowBackground = background }
            if props.badgeText == nil { props.badgeText = badge }
            if props.hidesSeparatorAbove == nil { props.hidesSeparatorAbove = hidesAbove }
            if props.hidesSeparatorBelow == nil { props.hidesSeparatorBelow = hidesBelow }
            if props.separatorTintAbove == nil { props.separatorTintAbove = tintAbove }
            if props.separatorTintBelow == nil { props.separatorTintBelow = tintBelow }
        }
    }

    private final class LastLook {
        let look: RowLook
        init(_ look: RowLook) { self.look = look }
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var props = WidgetProperties()
        modifiers.applying(to: &props, environment: environment)
        if primaryAction != nil {
            props.gestureKind = "tap"
            props.doubleValue = reconciler.backend.opensRowsOnTap ? 1 : 2
        }
        let menu = _FilledWhenOpened(menuItems, on: node, reconciler)
        if menu.isWaiting { props.fillsWhenOpened = true }
        let action = props.isDisabled == true ? nil : primaryAction
        let look = (node.stateBackings[104] as? LastLook)?.look ?? RowLook()
        func show(_ look: RowLook) {
            var props = props
            look.fill(&props)
            if let index = look.rowIndex, let list = environment.listOfTags {
                props.listRowIndex = index
                props.listRowIsSelected = list.isSelected(rowAt: index)
            }
            _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .contextMenu, properties: props), action: action)
        }
        show(look)

        let baseID = node.identity.appending(.slot(0))
        let baseNode = reconciler.reconcile(
            view: content,
            existing: node.childrenByIdentity[baseID],
            identity: baseID,
            environment: environment,
            modifiers: ModifierContext(),
            parent: node
        )
        let newLook = RowLook(of: baseNode)
        if newLook != look {
            node.stateBackings[104] = LastLook(newLook)
            show(newLook)
        }

        menu.listen()
        reconciler.attachChildren([baseNode] + menu.nodes(of: menuItems, at: node.identity.appending(.slot(1)), environment), to: node)
    }
}

/// `.contextMenu(forSelectionType:menu:primaryAction:)`, for the list or table it is on.
struct _SelectionMenu {
    let accepts: @MainActor (AnyHashable) -> Bool
    let items: @MainActor (Set<AnyHashable>) -> AnyView
    let primaryAction: (@MainActor (Set<AnyHashable>) -> Void)?

    /// The menu of the row for `value`: about all that is selected if the row is, or else about the row.
    @MainActor func row(_ value: AnyHashable, selection: Set<AnyHashable>, isEditing: Bool) -> _RowMenu? {
        guard accepts(value) else { return nil }
        nonisolated(unsafe) let values = selection.contains(value) ? selection : [value] // only used on the main actor
        let action = isEditing ? nil : primaryAction.map { action in { @MainActor in action(values) } }
        return _RowMenu(items: items(values), primaryAction: action)
    }
}

struct _RowMenu {
    let items: AnyView
    let primaryAction: (@MainActor () -> Void)?

    @MainActor func around<Row: View>(_ row: Row) -> _ContextMenuPresentationView<Row, AnyView> {
        _ContextMenuPresentationView(content: row, menuItems: items, primaryAction: primaryAction)
    }
}

// MARK: - View Extension Presentation Modifiers

public extension View {
    func sheet<SheetContent: View>(
        isPresented: Binding<Bool>,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder content: @escaping @MainActor () -> SheetContent
    ) -> _SheetPresentationView<Self, SheetContent> {
        _SheetPresentationView(
            content: self,
            isPresented: isPresented,
            onDismiss: onDismiss,
            sheetContent: content
        )
    }

    func sheet<Item: Identifiable, SheetContent: View>(
        item: Binding<Item?>,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder content: @escaping @MainActor (Item) -> SheetContent
    ) -> _SheetItemPresentationView<Self, Item, SheetContent> {
        _SheetItemPresentationView(
            content: self,
            item: item,
            onDismiss: onDismiss,
            sheetContent: content
        )
    }

    func popover<PopoverContent: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping @MainActor () -> PopoverContent
    ) -> _PopoverPresentationView<Self, PopoverContent> {
        _PopoverPresentationView(
            content: self,
            isPresented: isPresented,
            popoverContent: content
        )
    }

    /// Hosts choose the place next to the view, and which side it is on.
    func popover<PopoverContent: View>(
        isPresented: Binding<Bool>,
        attachmentAnchor: PopoverAttachmentAnchor = .rect(.bounds),
        arrowEdge: Edge?,
        @ViewBuilder content: @escaping @MainActor () -> PopoverContent
    ) -> _PopoverPresentationView<Self, PopoverContent> {
        popover(isPresented: isPresented, content: content)
    }

    func popover<PopoverContent: View>(
        isPresented: Binding<Bool>,
        attachmentAnchor: PopoverAttachmentAnchor,
        @ViewBuilder content: @escaping @MainActor () -> PopoverContent
    ) -> _PopoverPresentationView<Self, PopoverContent> {
        popover(isPresented: isPresented, content: content)
    }

    func popover<Item: Identifiable, PopoverContent: View>(
        item: Binding<Item?>,
        attachmentAnchor: PopoverAttachmentAnchor = .rect(.bounds),
        arrowEdge: Edge?,
        @ViewBuilder content: @escaping @MainActor (Item) -> PopoverContent
    ) -> _PopoverItemPresentationView<Self, Item, PopoverContent> {
        popover(item: item, content: content)
    }

    func popover<Item: Identifiable, PopoverContent: View>(
        item: Binding<Item?>,
        attachmentAnchor: PopoverAttachmentAnchor,
        @ViewBuilder content: @escaping @MainActor (Item) -> PopoverContent
    ) -> _PopoverItemPresentationView<Self, Item, PopoverContent> {
        popover(item: item, content: content)
    }

    func popover<Item: Identifiable, PopoverContent: View>(
        item: Binding<Item?>,
        @ViewBuilder content: @escaping @MainActor (Item) -> PopoverContent
    ) -> _PopoverItemPresentationView<Self, Item, PopoverContent> {
        _PopoverItemPresentationView(
            content: self,
            item: item,
            popoverContent: content
        )
    }

    @_disfavoredOverload
    func alert(
        _ title: String,
        isPresented: Binding<Bool>,
        message: String? = nil
    ) -> _AlertPresentationView<Self, EmptyView, EmptyView> {
        _AlertPresentationView(
            content: self,
            title: title,
            messageText: message,
            isPresented: isPresented,
            actions: { EmptyView() },
            message: { EmptyView() }
        )
    }

    @_disfavoredOverload
    func alert<Actions: View>(
        _ title: String,
        isPresented: Binding<Bool>,
        @ViewBuilder actions: @escaping @MainActor () -> Actions
    ) -> _AlertPresentationView<Self, Actions, EmptyView> {
        _AlertPresentationView(
            content: self,
            title: title,
            messageText: nil,
            isPresented: isPresented,
            actions: actions,
            message: { EmptyView() }
        )
    }

    @_disfavoredOverload
    func alert<Actions: View, Message: View>(
        _ title: String,
        isPresented: Binding<Bool>,
        @ViewBuilder actions: @escaping @MainActor () -> Actions,
        @ViewBuilder message: @escaping @MainActor () -> Message
    ) -> _AlertPresentationView<Self, Actions, Message> {
        _AlertPresentationView(
            content: self,
            title: title,
            messageText: nil,
            isPresented: isPresented,
            actions: actions,
            message: message
        )
    }

    @_disfavoredOverload
    func alert<Actions: View, T>(
        _ title: String,
        isPresented: Binding<Bool>,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions
    ) -> _AlertPresentationView<Self, _OptionalView<Actions>, EmptyView> {
        _AlertPresentationView(
            content: self,
            title: title,
            messageText: nil,
            isPresented: isPresented,
            actions: { _OptionalView(data.map(actions)) },
            message: { EmptyView() }
        )
    }

    @_disfavoredOverload
    func alert<Actions: View, Message: View, T>(
        _ title: String,
        isPresented: Binding<Bool>,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions,
        @ViewBuilder message: @escaping @MainActor (T) -> Message
    ) -> _AlertPresentationView<Self, _OptionalView<Actions>, _OptionalView<Message>> {
        _AlertPresentationView(
            content: self,
            title: title,
            messageText: nil,
            isPresented: isPresented,
            actions: { _OptionalView(data.map(actions)) },
            message: { _OptionalView(data.map(message)) }
        )
    }

    func alert(
        _ title: Text,
        isPresented: Binding<Bool>,
        message: String? = nil
    ) -> _AlertPresentationView<Self, EmptyView, EmptyView> {
        alert(title.content, isPresented: isPresented, message: message)
    }

    func alert<Actions: View>(
        _ title: Text,
        isPresented: Binding<Bool>,
        @ViewBuilder actions: @escaping @MainActor () -> Actions
    ) -> _AlertPresentationView<Self, Actions, EmptyView> {
        alert(title.content, isPresented: isPresented, actions: actions)
    }

    func alert<Actions: View, Message: View>(
        _ title: Text,
        isPresented: Binding<Bool>,
        @ViewBuilder actions: @escaping @MainActor () -> Actions,
        @ViewBuilder message: @escaping @MainActor () -> Message
    ) -> _AlertPresentationView<Self, Actions, Message> {
        alert(title.content, isPresented: isPresented, actions: actions, message: message)
    }

    func alert<Actions: View, T>(
        _ title: Text,
        isPresented: Binding<Bool>,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions
    ) -> _AlertPresentationView<Self, _OptionalView<Actions>, EmptyView> {
        alert(title.content, isPresented: isPresented, presenting: data, actions: actions)
    }

    func alert<Actions: View, Message: View, T>(
        _ title: Text,
        isPresented: Binding<Bool>,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions,
        @ViewBuilder message: @escaping @MainActor (T) -> Message
    ) -> _AlertPresentationView<Self, _OptionalView<Actions>, _OptionalView<Message>> {
        alert(title.content, isPresented: isPresented, presenting: data, actions: actions, message: message)
    }

    func confirmationDialog<Actions: View>(
        _ title: Text,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping @MainActor () -> Actions
    ) -> _ConfirmationDialogPresentationView<Self, Actions, EmptyView> {
        confirmationDialog(title.content, isPresented: isPresented, titleVisibility: titleVisibility, actions: actions)
    }

    func confirmationDialog<Actions: View, Message: View>(
        _ title: Text,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping @MainActor () -> Actions,
        @ViewBuilder message: @escaping @MainActor () -> Message
    ) -> _ConfirmationDialogPresentationView<Self, Actions, Message> {
        confirmationDialog(title.content, isPresented: isPresented, titleVisibility: titleVisibility, actions: actions, message: message)
    }

    func confirmationDialog<Actions: View, T>(
        _ title: Text,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions
    ) -> _ConfirmationDialogPresentationView<Self, _OptionalView<Actions>, EmptyView> {
        confirmationDialog(title.content, isPresented: isPresented, titleVisibility: titleVisibility, presenting: data, actions: actions)
    }

    func confirmationDialog<Actions: View, Message: View, T>(
        _ title: Text,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions,
        @ViewBuilder message: @escaping @MainActor (T) -> Message
    ) -> _ConfirmationDialogPresentationView<Self, _OptionalView<Actions>, _OptionalView<Message>> {
        confirmationDialog(title.content, isPresented: isPresented, titleVisibility: titleVisibility, presenting: data, actions: actions, message: message)
    }

    @_disfavoredOverload
    func confirmationDialog<Actions: View>(
        _ title: String,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping @MainActor () -> Actions
    ) -> _ConfirmationDialogPresentationView<Self, Actions, EmptyView> {
        _ConfirmationDialogPresentationView(
            content: self,
            title: title,
            titleVisibility: titleVisibility,
            isPresented: isPresented,
            actions: actions,
            message: { EmptyView() }
        )
    }

    @_disfavoredOverload
    func confirmationDialog<Actions: View, Message: View>(
        _ title: String,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        @ViewBuilder actions: @escaping @MainActor () -> Actions,
        @ViewBuilder message: @escaping @MainActor () -> Message
    ) -> _ConfirmationDialogPresentationView<Self, Actions, Message> {
        _ConfirmationDialogPresentationView(
            content: self,
            title: title,
            titleVisibility: titleVisibility,
            isPresented: isPresented,
            actions: actions,
            message: message
        )
    }

    @_disfavoredOverload
    func confirmationDialog<Actions: View, T>(
        _ title: String,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions
    ) -> _ConfirmationDialogPresentationView<Self, _OptionalView<Actions>, EmptyView> {
        _ConfirmationDialogPresentationView(
            content: self,
            title: title,
            titleVisibility: titleVisibility,
            isPresented: isPresented,
            actions: { _OptionalView(data.map(actions)) },
            message: { EmptyView() }
        )
    }

    @_disfavoredOverload
    func confirmationDialog<Actions: View, Message: View, T>(
        _ title: String,
        isPresented: Binding<Bool>,
        titleVisibility: Visibility = .automatic,
        presenting data: T?,
        @ViewBuilder actions: @escaping @MainActor (T) -> Actions,
        @ViewBuilder message: @escaping @MainActor (T) -> Message
    ) -> _ConfirmationDialogPresentationView<Self, _OptionalView<Actions>, _OptionalView<Message>> {
        _ConfirmationDialogPresentationView(
            content: self,
            title: title,
            titleVisibility: titleVisibility,
            isPresented: isPresented,
            actions: { _OptionalView(data.map(actions)) },
            message: { _OptionalView(data.map(message)) }
        )
    }

    func contextMenu<MenuItems: View>(
        @ViewBuilder menuItems: () -> MenuItems
    ) -> _ContextMenuPresentationView<Self, MenuItems> {
        _ContextMenuPresentationView(content: self, menuItems: menuItems())
    }

    /// A menu for the rows of the list or table in this view, which gets the values of the selected rows, or
    /// of the row it was opened on if that isn't selected. The primary action is for a double
    /// click, or a tap on Android. The empty part of a list has no menu.
    func contextMenu<I: Hashable, M: View>(
        forSelectionType itemType: I.Type = I.self,
        @ViewBuilder menu: @escaping @MainActor (Set<I>) -> M,
        primaryAction: (@MainActor (Set<I>) -> Void)? = nil
    ) -> _EnvironmentModifierView<Self> {
        func typed(_ values: Set<AnyHashable>) -> Set<I> { Set(values.compactMap { $0.base as? I }) }
        var action: (@MainActor (Set<AnyHashable>) -> Void)?
        if let primaryAction { action = { primaryAction(typed($0)) } }
        let selectionMenu = _SelectionMenu(accepts: { $0.base is I }, items: { AnyView(menu(typed($0))) }, primaryAction: action)
        return _EnvironmentModifierView(content: self) { $0.selectionMenu = selectionMenu }
    }
}

/// Where a popover points. Hosts put it next to the whole view.
public enum PopoverAttachmentAnchor {
    case rect(Anchor<CGRect>.Source)
    case point(UnitPoint)
}
