// Gradients (LinearGradient, RadialGradient), Shape.stroke, live .border/.shadow,
// withAnimation/.animation/.transition hooks, and full Accessibility modifiers.

// MARK: - Gradients

/// A stop of what is painted, with the color as backends get it.
package struct GradientStop: Equatable, Hashable, Sendable, Codable {
    package var color: _ColorValue
    package var location: Double

    nonisolated package init(color: _ColorValue, location: Double) {
        self.color = color
        self.location = location
    }
}

public struct Gradient: Equatable, Hashable, Sendable {
    public struct Stop: Equatable, Hashable, Sendable {
        public var color: Color
        public var location: CGFloat

        nonisolated public init(color: Color, location: CGFloat) {
            self.color = color
            self.location = location
        }
    }

    public var stops: [Stop]
    var space = ColorSpace.perceptual

    /// The colors for hosts, which mix them in sRGB: with more of them in between where SwiftUI would do it another way.
    /// They are closer together near the ends, where the two ways differ most: half as far off as eight even parts.
    nonisolated package var mixedStops: [GradientStop] {
        let stops = paintStops
        guard space == .perceptual, let first = stops.first else { return stops }
        return zip(stops, stops.dropFirst()).reduce(into: [first]) { result, pair in
            let (a, b) = pair
            if a.color != b.color, b.location > a.location, a.color.isMixable, b.color.isMixable {
                result += [0.03, 0.16, 0.5, 0.84, 0.97].map { part in
                    GradientStop(
                        color: .mixing(a.color, b.color) { $0.mixed(with: $1, part, in: .perceptual) }, location: a.location + (b.location - a.location) * part
                    )
                }
            }
            result.append(b)
        }
    }

    nonisolated package var paintStops: [GradientStop] {
        stops.map { GradientStop(color: $0.color.value, location: Double($0.location)) }
    }

    nonisolated public init(stops: [Stop]) {
        self.stops = stops
    }

    nonisolated public init(colors: [Color]) {
        if colors.count <= 1 {
            self.stops = colors.map { Stop(color: $0, location: 0) }
        } else {
            let denom = Double(colors.count - 1)
            self.stops = colors.enumerated().map { idx, color in
                Stop(color: color, location: CGFloat(Double(idx) / denom))
            }
        }
    }
}

public struct LinearGradient: _BuiltinView, Equatable, Sendable {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated public let gradient: Gradient
    nonisolated public let startPoint: UnitPoint
    nonisolated public let endPoint: UnitPoint

    nonisolated public init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) {
        self.gradient = gradient
        self.startPoint = startPoint
        self.endPoint = endPoint
    }

    nonisolated public init(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) {
        self.gradient = Gradient(colors: colors)
        self.startPoint = startPoint
        self.endPoint = endPoint
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var props = WidgetProperties()
        props.gradientStops = gradient.mixedStops
        props.gradientStart = startPoint
        props.gradientEnd = endPoint
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .linearGradient, properties: props)
        )
    }
}

public struct RadialGradient: _BuiltinView, Equatable, Sendable {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated public let gradient: Gradient
    nonisolated public let center: UnitPoint
    nonisolated public let startRadius: Double
    nonisolated public let endRadius: Double

    nonisolated public init(gradient: Gradient, center: UnitPoint, startRadius: Double, endRadius: Double) {
        self.gradient = gradient
        self.center = center
        self.startRadius = startRadius
        self.endRadius = endRadius
    }

    nonisolated public init(colors: [Color], center: UnitPoint, startRadius: Double, endRadius: Double) {
        self.gradient = Gradient(colors: colors)
        self.center = center
        self.startRadius = startRadius
        self.endRadius = endRadius
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var props = WidgetProperties()
        props.gradientStops = gradient.mixedStops
        props.gradientStart = center
        props.rangeLower = startRadius
        props.rangeUpper = endRadius
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .radialGradient, properties: props)
        )
    }
}

// MARK: - Shape.stroke

public struct _StrokedShapeView<S: Shape>: _BuiltinView, Animatable {
    public typealias Body = Never
    public var body: Never { fatalError() }

    nonisolated(unsafe) public private(set) var shape: S
    nonisolated public var animatableData: S.AnimatableData {
        get { shape.animatableData }
        set { shape.animatableData = newValue }
    }
    public let strokeColor: _ColorValue
    public let lineWidth: Double
    public let fillColor: _ColorValue?
    package let gradientStops: [GradientStop]?
    public let gradientStart: UnitPoint?
    public let gradientEnd: UnitPoint?
    var paint: _ShapePaint?
    var strokePaint: _ShapePaint?
    var blend: String?
    var dash: [Double] = []
    var ends: StrokeEnds?
    /// Whether the line is that of `strokeBorder`.
    var isInside = false

    package init(
        shape: S,
        strokeColor: _ColorValue,
        lineWidth: Double,
        fillColor: _ColorValue? = nil,
        gradientStops: [GradientStop]? = nil,
        gradientStart: UnitPoint? = nil,
        gradientEnd: UnitPoint? = nil
    ) {
        self.shape = shape
        self.strokeColor = strokeColor
        self.lineWidth = lineWidth
        self.fillColor = fillColor
        self.gradientStops = gradientStops
        self.gradientStart = gradientStart
        self.gradientEnd = gradientEnd
    }

    public func fill<ST: ShapeStyle>(_ content: ST) -> _StrokedShapeView<S> {
        let linear = content as? LinearGradient
        var view = _StrokedShapeView(
            shape: shape,
            strokeColor: strokeColor,
            lineWidth: lineWidth,
            fillColor: linear?.gradient.paintStops.first?.color ?? content._resolvedColorValue ?? .primary,
            gradientStops: linear?.gradient.mixedStops,
            gradientStart: linear?.startPoint,
            gradientEnd: linear?.endPoint
        )
        if linear == nil { view.paint = (content as? any _PaintingStyle)?.paint }
        view.strokePaint = strokePaint
        view.blend = blend ?? (content as? AnyShapeStyle)?.blend
        view.dash = dash
        view.ends = ends
        view.isInside = isInside
        return view
    }

    func _reconcile(
        into node: ViewNode,
        reconciler: Reconciler,
        environment: EnvironmentValues,
        modifiers: ModifierContext
    ) {
        var modifiers = modifiers
        if let blend, modifiers.blendMode == nil { modifiers.blendMode = blend }
        if fillColor == nil, gradientStops == nil, paint == nil { modifiers.letTouchesThrough() }
        let fillPaint = paint ?? gradientStops.map {
            _ShapePaint(kind: .linear, stops: $0, start: gradientStart ?? .top, end: gradientEnd ?? .bottom)
        }
        let followsContainer = shape is ContainerRelativeShape && environment.containerShape != nil
        let isMirroredPath = shape is Path && shape.isMirrored(in: environment) // drawn at a known size
        if isMirroredPath || !(shape is Path) && (shape.isDrawn(in: modifiers.frame, roundsCircles: reconciler.backend.clipsToCircles) || followsContainer || paint != nil || strokePaint != nil || !dash.isEmpty
            || StrokeStyle.needsDrawing(lineWidth, isInside: isInside)) {
            _ShapeDrawing(
                path: shape.outline(following: environment), fill: fillColor, paint: fillPaint,
                stroke: strokeColor, strokePaint: strokePaint, lineWidth: lineWidth, isInside: isInside, dash: dash, ends: ends
            )
            .reconcile(into: node, reconciler: reconciler, environment: environment, modifiers: modifiers)
            return
        }
        var props = WidgetProperties()
        props.shapeKind = shape._shapeKind
        props.cornerRadius = shape._shapeCornerRadius
        if let path = shape as? Path {
            var commands: [CanvasDrawCommand] = []
            let box = path.boundingRect
            if fillColor != nil || fillPaint != nil {
                let paint = fillPaint ?? _ShapePaint(color: fillColor ?? .primary)
                commands += paint.commands(path.elements, placed: paint.placed(in: box))
            }
            let paint = strokePaint ?? _ShapePaint(color: strokeColor)
            commands += paint.commands(
                path.elements, placed: paint.placed(in: box),
                stroke: CanvasStroke(lineWidth: lineWidth, dash: dash, ends: ends)
            )
            props.canvasCommands = commands
            modifiers.applying(to: &props, environment: environment)
            _ = reconciler.upsertWidget(
                on: node,
                descriptor: WidgetDescriptor(kind: .canvas, properties: props)
            )
            return
        }
        if let stops = gradientStops, stops.count >= 2 {
            props.gradientStops = stops
            props.gradientStart = gradientStart
            props.gradientEnd = gradientEnd
            props.color = nil
        } else {
            props.color = fillColor
        }
        props.strokeColor = strokeColor
        props.strokeWidth = lineWidth
        modifiers.applying(to: &props, environment: environment)
        _ = reconciler.upsertWidget(
            on: node,
            descriptor: WidgetDescriptor(kind: .shape, properties: props)
        )
    }
}

public extension Shape {
    /// The outline alone, in the primary color.
    func stroke(lineWidth: CGFloat = 1, antialiased: Bool = true) -> _StrokedShapeView<Self> { stroke(Color.primary, lineWidth: lineWidth) }

    func stroke(style: StrokeStyle, antialiased: Bool = true) -> _StrokedShapeView<Self> { stroke(Color.primary, style: style) }

    func strokeBorder(lineWidth: CGFloat = 1, antialiased: Bool = true) -> _StrokedShapeView<Self> { strokeBorder(Color.primary, lineWidth: lineWidth) }

    func strokeBorder(style: StrokeStyle, antialiased: Bool = true) -> _StrokedShapeView<Self> { strokeBorder(Color.primary, style: style) }

    func stroke<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> _StrokedShapeView<Self> {
        stroke(content, style: StrokeStyle(lineWidth: lineWidth))
    }

    func stroke<S: ShapeStyle>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> _StrokedShapeView<Self> {
        var view = _StrokedShapeView(
            shape: self, strokeColor: content._resolvedColorValue ?? .primary, lineWidth: Double(style.lineWidth)
        )
        view.strokePaint = (content as? any _PaintingStyle)?.paint
        view.blend = (content as? AnyShapeStyle)?.blend
        view.dash = style.dash.map { Double($0) }
        view.ends = StrokeEnds(style)
        return view
    }

    func strokeBorder<S: ShapeStyle>(_ content: S, lineWidth: CGFloat = 1, antialiased: Bool = true) -> _StrokedShapeView<Self> {
        strokeBorder(content, style: StrokeStyle(lineWidth: lineWidth))
    }

    func strokeBorder<S: ShapeStyle>(_ content: S, style: StrokeStyle, antialiased: Bool = true) -> _StrokedShapeView<Self> {
        var view = stroke(content, style: style)
        view.isInside = true
        return view
    }
}

// MARK: - Live Styling, Animation & Accessibility View Modifiers

public extension View {
    nonisolated func border(_ color: Color, width: Double = 1) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.borderColor = color.value
            $0.borderWidth = width
        }
    }

    nonisolated func border<S: ShapeStyle>(_ content: S, width: Double = 1) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.borderColor = content._resolvedColorValue
            $0.borderWidth = width
        }
    }

    nonisolated func shadow(
        color: Color = .black,
        radius: Double,
        x: Double = 0,
        y: Double = 0
    ) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.shadowColor = color.value
            $0.shadowRadius = radius
            $0.shadowX = x
            $0.shadowY = y
        }
    }

    nonisolated func animation<V: Equatable>(_ animation: Animation?, value: V) -> _ValueAnimationModifierView<Self, V> {
        _ValueAnimationModifierView(content: self, animation: animation, value: value)
    }

    nonisolated func accessibilityHint(_ hintKey: LocalizedStringKey) -> _ModifierView<Self> { accessibilityHint(hintKey.stringValue) }

    @_disfavoredOverload
    nonisolated func accessibilityHint(_ hint: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.accessibilityHint = hint }
    }

    nonisolated func accessibilityValue(_ valueKey: LocalizedStringKey) -> _ModifierView<Self> { accessibilityValue(valueKey.stringValue) }

    @_disfavoredOverload
    nonisolated func accessibilityValue(_ value: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.accessibilityValue = value }
    }

    nonisolated func accessibilityHidden(_ hidden: Bool) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.accessibilityHidden = hidden }
    }

    nonisolated func accessibilityIdentifier(_ identifier: String) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.accessibilityIdentifier = identifier }
    }
}
