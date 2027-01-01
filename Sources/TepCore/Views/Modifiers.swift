// Core SwiftUI-compatible modifiers, environment injection, lifecycle hooks,
// identity overrides, keyboard shortcuts, and sheet/alert presentations.

// MARK: - Modifier Wrapper Views

public struct _ModifierView<Content: View>: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let transform: @MainActor (inout ModifierContext) -> Void

    nonisolated init(
        content: Content,
        transform: @escaping @MainActor (inout ModifierContext) -> Void
    ) {
        self.content = content
        self.transform = transform
    }

    @inline(never)
    func isSameInput(as other: Self) -> Bool {
        guard SameInputs.areSame(content, other.content) else { return false }
        if SameInputs.areSame(transform, other.transform) { return true }
        var lhs = ModifierContext()
        lhs.listRowIndex = 0
        transform(&lhs)
        var rhs = ModifierContext()
        rhs.listRowIndex = 0
        other.transform(&rhs)
        return lhs.isSame(as: rhs)
    }

    // These are on their own so that what they need isn't on the stack while the views inside are made.

    /// Whether a frame with a guide of the app's, or a fixed ratio, shows the content in a way of its own.
    @inline(never)
    private func showsOtherwise(
        _ own: ModifierContext, into node: ViewNode, reconciler: Reconciler, environment: EnvironmentValues, modifiers: ModifierContext
    ) -> Bool {
        let childIdentity = node.identity.appending(.slot(0))

        if let frame = own.frame, frame.alignment.isCustom {
            _GuidedFrame(content: content, frame: frame)
                .reconciled(into: node, reconciler: reconciler, environment: environment, modifiers: modifiers)
            return true
        }

        if let ratio = own.aspectRatio, own.aspectRatioContentMode != "fill", reconciler.backend.boxesFixedRatios {
            var props = WidgetProperties()
            modifiers.applying(to: &props, environment: environment)
            props.gestureKind = "ratio"
            props.aspectRatio = ratio
            _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .group, properties: props))
            reconciler.attachChildren([reconciler.reconcile(
                view: content, existing: node.childrenByIdentity[childIdentity], identity: childIdentity,
                environment: environment, modifiers: ModifierContext(), parent: node, storedIn: Self.self
            )], to: node)
            return true
        }
        return false
    }

    /// Shows the box of the modifiers outside this one, and returns the others.
    @inline(never)
    private func showBox(
        on node: ViewNode, reconciler: Reconciler, environment: EnvironmentValues, modifiers: ModifierContext
    ) -> ModifierContext {
        // The modifiers outside this one draw or size a box of their own, which one widget
        // cannot also do for this one: `.background(.red).padding(4).background(.blue)`.
        let (box, rest) = modifiers.splitForBox()
        var props = WidgetProperties()
        box.applying(to: &props, environment: environment)
        props.font = nil
        props.foregroundColor = nil
        _ = reconciler.upsertWidget(on: node, descriptor: WidgetDescriptor(kind: .group, properties: props))
        return rest
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var own = ModifierContext()
        transform(&own)
        let childIdentity = node.identity.appending(.slot(0))
        if own.frame?.alignment.isCustom == true || own.aspectRatio != nil,
           showsOtherwise(own, into: node, reconciler: reconciler, environment: environment, modifiers: modifiers) { return }

        var inner = modifiers
        let framesRatio = own.aspectRatio != nil && own.aspectRatioContentMode != "fill" && modifiers.frame?.width != nil
            && modifiers.frame?.height != nil && reconciler.backend.boxesFramesOfRatios
        let needsBox = framesRatio || modifiers.needsOwnBox(around: own)
        if needsBox {
            inner = showBox(on: node, reconciler: reconciler, environment: environment, modifiers: modifiers)
        } else {
            reconciler.releaseWidget(of: node)
        }
        let outer = inner
        transform(&inner)
        inner.accumulate(own, over: outer)

        var childEnvironment = environment
        childEnvironment.inheritStyles(set: own, resolved: inner)
        let existingChild = node.childrenByIdentity[childIdentity]
        if let existingChild {
            existingChild.keep(ifSame: &inner)
            existingChild.keep(ifSame: &childEnvironment)
        }
        let childNode = reconciler.reconcile(
            view: content,
            existing: existingChild,
            identity: childIdentity,
            environment: childEnvironment,
            modifiers: inner,
            parent: node,
            storedIn: Self.self
        )
        if needsBox {
            reconciler.attachChildren([childNode], to: node)
        } else {
            reconciler.replaceChildren(of: node, with: [childNode])
        }
    }
}

/// `.animation(_:value:)`: animates the changes of an update in which `value` changed, and
/// only those. The first render and updates that leave `value` alone are not animated, as in
/// SwiftUI, so a view with a `.transition` does not play it when it first appears.
public struct _ValueAnimationModifierView<Content: View, Value: Equatable>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let animation: Animation?
    nonisolated(unsafe) let value: Value

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let previous = node.hasObservedValue ? node.previousObservedValue as? Value : nil
        node.hasObservedValue = true
        node.previousObservedValue = value
        var nextModifiers = modifiers
        var transaction = reconciler.transaction
        if let previous, previous != value, !transaction.disablesAnimations {
            nextModifiers.animationName = animation?.name
            transaction.animation = animation
        }
        reconciler.updating(with: transaction) {
            let childIdentity = node.identity.appending(.slot(0))
            let childNode = reconciler.reconcile(
                view: content,
                existing: node.childrenByIdentity[childIdentity],
                identity: childIdentity,
                environment: environment,
                modifiers: nextModifiers,
                parent: node,
                storedIn: Self.self
            )
            reconciler.replaceChildren(of: node, with: [childNode])
        }
    }
}

@MainActor
private enum _EnvironmentProbe {
    static let base = EnvironmentValues()
}

public struct _EnvironmentModifierView<Content: View>: _BuiltinView, _ComparedInput {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let transform: @MainActor (inout EnvironmentValues) -> Void
    /// For `.preferredColorScheme`.
    var preferredScheme: ColorScheme??
    /// True when `transform` writes values directly without depending on incoming environment state.
    var isPureSetter = false

    func isSameInput(as other: Self) -> Bool {
        guard preferredScheme == other.preferredScheme,
              SameInputs.areSame(content, other.content) else { return false }
        if SameInputs.areSame(transform, other.transform) { return true }
        guard isPureSetter, other.isPureSetter else { return false }
        var lhs = _EnvironmentProbe.base
        transform(&lhs)
        var rhs = _EnvironmentProbe.base
        other.transform(&rhs)
        return lhs.isUnchanged(from: rhs) || SameInputs.areSame(lhs, rhs)
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var nextEnv = environment
        transform(&nextEnv)
        if let preferredScheme {
            node.prefer(preferredScheme, in: environment)
            node.preferences[ObjectIdentifier(PreferredColorSchemeKey.self)] = preferredScheme
        }
        let childIdentity = node.identity.appending(.slot(0))
        let existing = node.childrenByIdentity[childIdentity]
        existing?.keep(ifSame: &nextEnv)
        let childNode = reconciler.reconcile(
            view: content,
            existing: existing,
            identity: childIdentity,
            environment: nextEnv,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public struct _ExplicitIDView<Content: View, ID: Hashable>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    nonisolated(unsafe) let explicitID: ID

    nonisolated init(content: Content, explicitID: ID) {
        self.content = content
        self.explicitID = explicitID
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childIdentity = node.identity.appending(.explicit(_AnyHashableSendable(explicitID)))
        var environment = environment, modifiers = modifiers
        if let targets = environment.scrollTargets.forRows {
            modifiers.positionSources = (modifiers.positionSources ?? []) + [targets.source(for: _AnyHashableSendable(explicitID))]
            environment.scrollTargets.forRows = nil
        }
        let existing = node.childrenByIdentity[childIdentity]
        let childNode: ViewNode
        let visibility = environment.scrollTargets.visibilityForRows
        if visibility.isEmpty {
            childNode = reconciler.reconcile(
                view: content, existing: existing, identity: childIdentity,
                environment: environment, modifiers: modifiers, parent: node, storedIn: Self.self
            )
        } else {
            environment.scrollTargets.visibilityForRows = []
            childNode = reconciler.reconcile(
                view: _VisibilityTarget(content: content, id: _AnyHashableSendable(explicitID), observers: visibility),
                existing: existing, identity: childIdentity, environment: environment, modifiers: modifiers, parent: node
            )
        }
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public struct _OnAppearView<Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let action: @MainActor () -> Void

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childIdentity = node.identity.appending(.slot(0))
        let existing = node.childrenByIdentity[childIdentity]
        let childNode = reconciler.reconcile(
            view: content,
            existing: existing,
            identity: childIdentity,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
        if !reconciler.isMeasurementProbe {
            let appearAction = action
            node.markHasLifecycle()
            node.onUncover = { [weak node, weak reconciler] in
                guard let node, let reconciler, reconciler.isMounted(node) else { return }
                node.hasAppeared = true
                reconciler.perform(.appearance, appearAction)
            }
        }
        if !reconciler.isMeasurementProbe, !environment.isPageCovered, !node.hasAppeared {
            if let unknown = environment.container?.unknown {
                return unknown.afterFirstSize { [weak node, weak reconciler] in
                    guard let node, let reconciler, reconciler.isMounted(node), !node.hasAppeared else { return }
                    node.hasAppeared = true
                    reconciler.perform(.appearance, action)
                }
            }
            node.hasAppeared = true
            reconciler.perform(.appearance, action)
        }
    }
}

public struct _OnDisappearView<Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let action: (@MainActor () -> Void)?

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        node.onDisappear = reconciler.isMeasurementProbe || environment.isPageCovered ? nil : action
        if !reconciler.isMeasurementProbe, let disappearAction = action {
            node.markHasLifecycle()
            node.onUncover = { [weak node] in
                node?.onDisappear = disappearAction
            }
        } else {
            node.onUncover = nil
        }
        let childIdentity = node.identity.appending(.slot(0))
        let existing = node.childrenByIdentity[childIdentity]
        let childNode = reconciler.reconcile(
            view: content,
            existing: existing,
            identity: childIdentity,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
    }
}

public struct _OnOpenURLView<Content: View>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let action: @MainActor (URL) -> Void

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childIdentity = node.identity.appending(.slot(0))
        let existing = node.childrenByIdentity[childIdentity]
        let childNode = reconciler.reconcile(
            view: content,
            existing: existing,
            identity: childIdentity,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])
        if !reconciler.isMeasurementProbe {
            let key = node.nodeID, window = reconciler.windowActivity, urlAction = action
            node.markHasLifecycle()
            let install: @MainActor () -> Void = { [weak node] in
                TepPlatformIncomingURLCenter.shared.setHandler(forKey: key, in: window, urlAction)
                node?.onDisappear = {
                    TepPlatformIncomingURLCenter.shared.removeHandler(forKey: key, in: window)
                }
            }
            node.onUncover = install
            if !environment.isPageCovered {
                install()
            }
        } else {
            node.onDisappear = nil
            node.onUncover = nil
        }
    }
}

public struct _OnChangeView<Content: View, Value: Equatable>: _BuiltinView {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) let content: Content
    let value: Value
    var initial = false
    let action: @MainActor (_ oldValue: Value, _ newValue: Value) -> Void

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        let childIdentity = node.identity.appending(.slot(0))
        let existing = node.childrenByIdentity[childIdentity]
        let childNode = reconciler.reconcile(
            view: content,
            existing: existing,
            identity: childIdentity,
            environment: environment,
            modifiers: modifiers,
            parent: node,
            storedIn: Self.self
        )
        reconciler.replaceChildren(of: node, with: [childNode])

        guard !reconciler.isMeasurementProbe else { return }
        if node.hasObservedValue, let previous = node.previousObservedValue as? Value {
            if previous != value {
                node.previousObservedValue = value
                reconciler.perform(.change) { action(previous, value) }
            }
        } else if let unknown = environment.container?.unknown {
            unknown.afterFirstSize { [weak node, weak reconciler] in
                guard let node, let reconciler, reconciler.isMounted(node), !node.hasObservedValue else { return }
                begin(in: node, reconciler)
            }
        } else {
            begin(in: node, reconciler)
        }
    }

    private func begin(in node: ViewNode, _ reconciler: Reconciler) {
        node.hasObservedValue = true
        node.previousObservedValue = value
        if initial { reconciler.perform(.appearance) { action(value, value) } }
    }
}

extension FrameConstraints {
    /// Whether the padding of what is in this frame is part of the frame's size. Where it takes all the room that makes no difference.
    package var countsPadding: Bool {
        width != nil || height != nil || (minWidth ?? 0) > 0 || (minHeight ?? 0) > 0
            || maxWidth.map(\.isFinite) == true || maxHeight.map(\.isFinite) == true
    }
}

// MARK: - View Extension Modifiers

public extension View {
    nonisolated func padding(_ insets: EdgeInsets) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            // Modifiers apply outermost first: a background or border already set wraps this padding.
            let insideBackground = $0.backgroundColor != nil || $0.borderColor != nil
            // Likewise a frame with a size already set is outside this padding.
            let insideFrame = $0.frame?.countsPadding == true
            if let outer = $0.padding,
               ($0.paddingInsideBackground ?? false) == insideBackground,
               ($0.paddingInsideFrame ?? false) == insideFrame {
                // Paddings with nothing drawn between them nest, so their insets add up:
                // .padding(.horizontal, 12).padding(.vertical, 8) pads on all four sides.
                $0.padding = EdgeInsets(
                    top: outer.top + insets.top,
                    leading: outer.leading + insets.leading,
                    bottom: outer.bottom + insets.bottom,
                    trailing: outer.trailing + insets.trailing
                )
            } else {
                $0.padding = insets
            }
            $0.paddingInsideBackground = insideBackground
            $0.paddingInsideFrame = insideFrame
        }
    }

    nonisolated func padding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil) -> _ModifierView<Self> {
        padding(EdgeInsets(edges: edges, length: length ?? 16))
    }

    nonisolated func padding(_ length: CGFloat) -> _ModifierView<Self> {
        padding(.all, length)
    }

    nonisolated func frame(
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        alignment: Alignment = .center
    ) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.frame = FrameConstraints(
                width: width.map(Double.init),
                height: height.map(Double.init),
                alignment: alignment
            )
        }
    }

    nonisolated func frame(
        minWidth: CGFloat? = nil,
        idealWidth: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        minHeight: CGFloat? = nil,
        idealHeight: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        alignment: Alignment = .center
    ) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.frame = FrameConstraints(
                minWidth: minWidth.map(Double.init),
                idealWidth: idealWidth.map(Double.init),
                maxWidth: maxWidth.map(Double.init),
                minHeight: minHeight.map(Double.init),
                idealHeight: idealHeight.map(Double.init),
                maxHeight: maxHeight.map(Double.init),
                alignment: alignment
            )
        }
    }

    nonisolated func font(_ font: Font?) -> _ModifierView<Self> {
        _ModifierView(content: self) { ctx in
            if var resolved = font {
                if resolved.design == .default, let inheritedDesign = ctx.font?.design, inheritedDesign != .default {
                    resolved.design = inheritedDesign
                }
                ctx.font = resolved
            } else {
                ctx.font = nil
            }
        }
    }

    nonisolated func foregroundColor(_ color: Color?) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.foregroundColor = color?.value }
    }

    nonisolated func opacity(_ opacity: Double) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.opacity = opacity }
    }

    nonisolated func disabled(_ disabled: Bool) -> _EnvironmentModifierView<Self> {
        _EnvironmentModifierView(content: self, transform: { env in
            if disabled {
                env.isEnabled = false
            }
        }, isPureSetter: true)
    }

    nonisolated func environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) -> _EnvironmentModifierView<Self> {
        nonisolated(unsafe) let keyPath = keyPath, value = value
        return _EnvironmentModifierView(content: self, transform: { env in
            // Writing through a key path reads the old value first, which here is the window's.
            if keyPath == \EnvironmentValues.viewportSize, let size = value as? CGSize {
                env.viewportSize = size
            } else {
                env[keyPath: keyPath] = value
            }
        }, isPureSetter: true)
    }

    nonisolated func environment<T: AnyObject>(_ object: T?) -> _EnvironmentModifierView<Self> {
        nonisolated(unsafe) let object = object
        return _EnvironmentModifierView(content: self, transform: { env in
            env[T.self] = object
        }, isPureSetter: true)
    }

    @_disfavoredOverload
    nonisolated func navigationTitle(_ title: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.navigationTitle = title }
    }

    nonisolated func navigationTitle(_ titleKey: LocalizedStringKey) -> _ModifierView<Self> {
        navigationTitle(titleKey.stringValue)
    }

    nonisolated func navigationTitle(_ title: Text) -> _ModifierView<Self> {
        navigationTitle(title.content)
    }

    nonisolated func accessibilityShowsLargeContentViewer() -> Self {
        _hasNoEffectYet()
        return self
    }

    nonisolated func accessibilityShowsLargeContentViewer<V: View>(
        @ViewBuilder _ largeContentView: () -> V
    ) -> Self {
        _ = largeContentView
        _hasNoEffectYet()
        return self
    }

    nonisolated func dynamicTypeSize(_ size: DynamicTypeSize) -> _EnvironmentModifierView<Self> {
        _EnvironmentModifierView(content: self, transform: { env in
            env.dynamicTypeSize = size
        }, isPureSetter: true)
    }

    nonisolated func dynamicTypeSize<T: RangeExpression>(
        _ range: T
    ) -> _EnvironmentModifierView<Self> where T.Bound == DynamicTypeSize {
        nonisolated(unsafe) let allowed = range
        return _EnvironmentModifierView(content: self) { env in
            let current = env.dynamicTypeSize
            if !allowed.contains(current) {
                if let clamped = DynamicTypeSize.allCases.last(where: { allowed.contains($0) && $0 < current })
                    ?? DynamicTypeSize.allCases.first(where: { allowed.contains($0) }) {
                    env.dynamicTypeSize = clamped
                }
            }
        }
    }

    nonisolated func keyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command) -> some View {
        keyboardShortcut(KeyboardShortcut(key, modifiers: modifiers))
    }

    @_disfavoredOverload
    nonisolated func accessibilityLabel(_ label: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.accessibilityLabel = label }
    }

    nonisolated func accessibilityLabel(_ labelKey: LocalizedStringKey) -> _ModifierView<Self> {
        accessibilityLabel(labelKey.stringValue)
    }

    nonisolated func help(_ text: Text) -> _ModifierView<Self> { help(text.content) }

    @_disfavoredOverload
    nonisolated func help(_ text: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.helpText = text }
    }

    nonisolated func id<ID: Hashable>(_ id: ID) -> _ExplicitIDView<Self, ID> {
        _ExplicitIDView(content: self, explicitID: id)
    }

    func onAppear(perform action: @escaping @MainActor () -> Void) -> _OnAppearView<Self> {
        _OnAppearView(content: self, action: action)
    }

    func onDisappear(perform action: (@MainActor () -> Void)? = nil) -> _OnDisappearView<Self> {
        _OnDisappearView(content: self, action: action)
    }

    nonisolated func preferredColorScheme(_ colorScheme: ColorScheme?) -> _EnvironmentModifierView<Self> {
        _EnvironmentModifierView(content: self, transform: { env in
            if let colorScheme { env.follow(colorScheme) }
        }, preferredScheme: .some(colorScheme), isPureSetter: true)
    }

    func onChange<V: Equatable>(
        of value: V,
        _ action: @escaping @MainActor (_ oldValue: V, _ newValue: V) -> Void
    ) -> _OnChangeView<Self, V> {
        _OnChangeView(content: self, value: value, action: action)
    }
}
