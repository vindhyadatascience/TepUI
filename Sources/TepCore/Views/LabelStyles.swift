// `.labelStyle`: which parts of the labels inside show, or an app's own arrangement of them.

public struct LabelStyleConfiguration {
    public struct Title: View {
        let content: AnyView
        public var body: some View { content }
    }

    public struct Icon: View {
        let content: AnyView
        public var body: some View { content }
    }

    public let title: Title
    public let icon: Icon
}

@MainActor @preconcurrency
public protocol LabelStyle {
    associatedtype Body: View
    typealias Configuration = LabelStyleConfiguration

    @ViewBuilder
    func makeBody(configuration: Self.Configuration) -> Self.Body
}

public struct DefaultLabelStyle: LabelStyle, Sendable {
    nonisolated public init() {}
    public func makeBody(configuration: Configuration) -> some View { Label(configuration) }
}

public struct TitleAndIconLabelStyle: LabelStyle, Sendable {
    nonisolated public init() {}
    public func makeBody(configuration: Configuration) -> some View { Label(configuration) }
}

public struct IconOnlyLabelStyle: LabelStyle, Sendable {
    nonisolated public init() {}
    public func makeBody(configuration: Configuration) -> some View { configuration.icon }
}

public struct TitleOnlyLabelStyle: LabelStyle, Sendable {
    nonisolated public init() {}
    public func makeBody(configuration: Configuration) -> some View { configuration.title }
}

public extension LabelStyle where Self == DefaultLabelStyle {
    nonisolated static var automatic: DefaultLabelStyle { DefaultLabelStyle() }
}

public extension LabelStyle where Self == TitleAndIconLabelStyle {
    nonisolated static var titleAndIcon: TitleAndIconLabelStyle { TitleAndIconLabelStyle() }
}

public extension LabelStyle where Self == IconOnlyLabelStyle {
    nonisolated static var iconOnly: IconOnlyLabelStyle { IconOnlyLabelStyle() }
}

public extension LabelStyle where Self == TitleOnlyLabelStyle {
    nonisolated static var titleOnly: TitleOnlyLabelStyle { TitleOnlyLabelStyle() }
}

public extension Label where Title == LabelStyleConfiguration.Title, Icon == LabelStyleConfiguration.Icon {
    /// The label a style was given, in the standard arrangement.
    nonisolated init(_ configuration: LabelStyleConfiguration) {
        self.init(title: { configuration.title }, icon: { configuration.icon })
    }
}

public extension View {
    /// For the labels inside, and the buttons made with a title and an image.
    nonisolated func labelStyle<S: LabelStyle>(_ style: S) -> _EnvironmentModifierView<Self> {
        nonisolated(unsafe) let style = style
        return _EnvironmentModifierView(content: self, transform: { $0.inheritedStyles.labelStyle = _LabelStyleBox(style) }, isPureSetter: true)
    }
}

struct _LabelStyleBox: _StyleInput {
    enum Parts { case both, icon, title }

    /// What a built-in style shows; `nil` for an app's own style.
    let parts: Parts?
    nonisolated(unsafe) let style: Any
    let body: @MainActor (LabelStyleConfiguration) -> AnyView

    @MainActor init<S: LabelStyle>(_ style: S) {
        self.style = style
        parts = switch style {
        case is IconOnlyLabelStyle: .icon
        case is TitleOnlyLabelStyle: .title
        case is DefaultLabelStyle, is TitleAndIconLabelStyle: .both
        default: nil
        }
        body = { configuration in
            // A label inside the style's body has the standard arrangement.
            AnyView(_StyleBody(style: style) { $0.makeBody(configuration: configuration) }
                .environment(\.inheritedStyles.labelStyle, nil))
        }
    }
}

// MARK: - In a phone's bar

/// Where labels show only their icon, as in an iPhone's navigation bar, unless the app gives them a style.
public enum _BarLabels: Sendable {
    case asWritten
    /// In the bars of this host.
    case icons
    /// In the bar that this is in.
    case iconsHere
}

private struct BarLabelsKey: EnvironmentKey {
    static let defaultValue = _BarLabels.asWritten
}

private struct SecondaryActionsKey: EnvironmentKey { static let defaultValue = false }

extension EnvironmentValues {
    /// For hosts, before their views are mounted.
    public var _barLabels: _BarLabels {
        get { self[BarLabelsKey.self] }
        set { self[BarLabelsKey.self] = newValue }
    }

    /// For hosts that have a bar's secondary actions in a menu, where labels show their words too.
    public var _secondaryActionsAreInMenu: Bool {
        get { self[SecondaryActionsKey.self] }
        set { self[SecondaryActionsKey.self] = newValue }
    }

    /// For what a menu, a sheet or the like shows: it isn't in the bar, scroll view or page that it was opened from.
    mutating func enterPresentation() {
        if _barLabels == .iconsHere { _barLabels = .icons }
        if scrollContainer != nil { scrollContainer = nil }
        if pageContainer != nil { pageContainer = nil }
    }

    /// The style of a label with this title and symbol. One without an icon here keeps its words.
    @MainActor func labelStyle(title: String, symbol: String) -> _LabelStyleBox? {
        if let style = inheritedStyles.labelStyle { return style }
        guard _barLabels == .iconsHere, !title.isEmpty, SemanticSymbol.isKnown(symbol) else { return nil }
        return _LabelStyleBox(IconOnlyLabelStyle())
    }
}
