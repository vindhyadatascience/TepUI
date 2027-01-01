import Foundation
#if canImport(FoundationNetworking)
@_exported import FoundationNetworking
#endif

// Pass 8 SwiftUI drop-in compatibility types & modifiers surfaced by real-app Android ARM64
// cross-compilation trials (`strata-ajo`). Kept in a dedicated file to stay cleanly additive.

// MARK: - Keyboard Type & Autocapitalization

public enum UIKeyboardType: String, Equatable, Hashable, Sendable {
    case `default`
    case asciiCapable
    case numbersAndPunctuation
    case URL
    case numberPad
    case phonePad
    case namePhonePad
    case emailAddress
    case decimalPad
    case twitter
    case webSearch
    case asciiCapableNumberPad
}

public enum UITextAutocapitalizationType: String, Equatable, Hashable, Sendable {
    case none
    case words
    case sentences
    case allCharacters

    nonisolated var wireName: String {
        switch self {
        case .none: return "never"
        case .words: return "words"
        case .sentences: return "sentences"
        case .allCharacters: return "characters"
        }
    }
}

// MARK: - Presentation, Redaction, Visual & Table/Window Style Types

public struct RedactionReasons: OptionSet, Hashable, Sendable {
    public let rawValue: Int
    nonisolated public init(rawValue: Int) { self.rawValue = rawValue }
    public static let placeholder = RedactionReasons(rawValue: 1 << 0)
    public static let privacy = RedactionReasons(rawValue: 1 << 1)
}

public enum ToolbarTitleDisplayMode: String, Equatable, Hashable, Sendable {
    case automatic
    case inline
    case inlineLarge
    case large
}

public enum MenuActionDismissBehavior: String, Equatable, Hashable, Sendable {
    case automatic
    case enabled
    case disabled
}

public enum BadgeProminence: String, Equatable, Hashable, Sendable {
    case standard
    case increased
    case decreased
}

public struct SensoryFeedback: Hashable, Sendable {
    package enum Kind: Hashable, Sendable {
        case success, warning, error, selection, increase, decrease, start, stop, alignment, levelChange
        case impact(ImpactWeight, intensity: Double)
    }

    package let kind: Kind

    public static let success = SensoryFeedback(kind: .success)
    public static let warning = SensoryFeedback(kind: .warning)
    public static let error = SensoryFeedback(kind: .error)
    public static let selection = SensoryFeedback(kind: .selection)
    public static let increase = SensoryFeedback(kind: .increase)
    public static let decrease = SensoryFeedback(kind: .decrease)
    public static let start = SensoryFeedback(kind: .start)
    public static let stop = SensoryFeedback(kind: .stop)
    public static let alignment = SensoryFeedback(kind: .alignment)
    public static let levelChange = SensoryFeedback(kind: .levelChange)
    public static let pathComplete = SensoryFeedback(kind: .success)
    public static let impact = SensoryFeedback.impact()

    public static func impact(weight: ImpactWeight = .medium, intensity: Double = 1.0) -> SensoryFeedback {
        SensoryFeedback(kind: .impact(weight, intensity: intensity))
    }

    /// Something was pressed, and hasn't been let go of yet.
    public static func press(_ feedback: PressFeedback) -> SensoryFeedback { .impact(weight: feedback == .buttonIconOnly || feedback == .slider ? .light : .medium) }
    public static func release(_ feedback: ReleaseFeedback) -> SensoryFeedback { .impact(weight: .light) }
    public static func selection(_ feedback: SelectionFeedback) -> SensoryFeedback { .selection }

    public enum ImpactWeight: String, Equatable, Hashable, Sendable {
        case light, medium, heavy, soft, rigid
    }

    public typealias Weight = ImpactWeight

    public struct PressFeedback: Hashable, Sendable {
        private let name: String
        public static let button = PressFeedback(name: "button")
        public static let buttonIconOnly = PressFeedback(name: "buttonIconOnly")
        public static let slider = PressFeedback(name: "slider")
        public static let tab = PressFeedback(name: "tab")
        public static let toggle = PressFeedback(name: "toggle")
    }

    public struct ReleaseFeedback: Hashable, Sendable {
        private let name: String
        public static let slider = ReleaseFeedback(name: "slider")
    }

    public struct SelectionFeedback: Hashable, Sendable {
        private let name: String
        public static let on = SelectionFeedback(name: "on")
        public static let off = SelectionFeedback(name: "off")
        public static let minimum = SelectionFeedback(name: "minimum")
        public static let maximum = SelectionFeedback(name: "maximum")
    }
}

public extension Image {
    enum Scale: String, Equatable, Hashable, Sendable {
        case small
        case medium
        case large
    }
}

public struct AlternatingRowBackgroundBehavior: Hashable, Sendable {
    let alternates: Bool?
    /// As the style of the list or table says.
    public static let automatic = Self(alternates: nil)
    public static let enabled = Self(alternates: true)
    public static let disabled = Self(alternates: false)
}

struct _RowStyle: Equatable, Sendable {
    var alternates: Bool?
    var isBordered = false
}

private struct RowStyleKey: EnvironmentKey {
    static var defaultValue: _RowStyle { _RowStyle() }
}

extension EnvironmentValues {
    /// Of the lists and tables in this view.
    var rowStyle: _RowStyle {
        get { self[RowStyleKey.self] }
        set { self[RowStyleKey.self] = newValue }
    }
}

public protocol TableStyle: Sendable {
    var _isBordered: Bool { get }
    var _alternatesRows: Bool? { get }
}
public extension TableStyle {
    var _isBordered: Bool { false }
    var _alternatesRows: Bool? { nil }
}
public struct AutomaticTableStyle: TableStyle { nonisolated public init() {} }
public struct InsetTableStyle: TableStyle {
    public let _alternatesRows: Bool?
    nonisolated public init() { _alternatesRows = nil }
    nonisolated public init(alternatesRowBackgrounds: Bool) { _alternatesRows = alternatesRowBackgrounds }
}
public struct BorderedTableStyle: TableStyle {
    public let _alternatesRows: Bool?
    public var _isBordered: Bool { true }
    nonisolated public init() { _alternatesRows = nil }
    nonisolated public init(alternatesRowBackgrounds: Bool) { _alternatesRows = alternatesRowBackgrounds }
}
public extension TableStyle where Self == AutomaticTableStyle {
    static var automatic: AutomaticTableStyle { AutomaticTableStyle() }
}
public extension TableStyle where Self == InsetTableStyle {
    static var inset: InsetTableStyle { InsetTableStyle() }
    static func inset(alternatesRowBackgrounds: Bool) -> InsetTableStyle {
        InsetTableStyle(alternatesRowBackgrounds: alternatesRowBackgrounds)
    }
}
public extension TableStyle where Self == BorderedTableStyle {
    static var bordered: BorderedTableStyle { BorderedTableStyle() }
    static func bordered(alternatesRowBackgrounds: Bool) -> BorderedTableStyle {
        BorderedTableStyle(alternatesRowBackgrounds: alternatesRowBackgrounds)
    }
}

public protocol WindowStyle: Sendable {}

extension WindowStyle {
    var titleBar: TepWindowTraits.TitleBar { self is PlainWindowStyle ? .absent : self is HiddenTitleBarWindowStyle ? .hidden : .shown }
}

public struct DefaultWindowStyle: WindowStyle { nonisolated public init() {} }
public struct HiddenTitleBarWindowStyle: WindowStyle { nonisolated public init() {} }
public struct PlainWindowStyle: WindowStyle { nonisolated public init() {} }
public extension WindowStyle where Self == DefaultWindowStyle {
    static var automatic: DefaultWindowStyle { DefaultWindowStyle() }
}
public extension WindowStyle where Self == HiddenTitleBarWindowStyle {
    static var hiddenTitleBar: HiddenTitleBarWindowStyle { HiddenTitleBarWindowStyle() }
}
public extension WindowStyle where Self == PlainWindowStyle {
    static var plain: PlainWindowStyle { PlainWindowStyle() }
}

// MARK: - View & Scene Modifiers

public extension View {
    nonisolated func keyboardType(_ type: UIKeyboardType) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.keyboardType = type.rawValue
        }
    }

    nonisolated func autocapitalization(_ style: UITextAutocapitalizationType) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.autocapitalization = style.wireName
        }
    }

    nonisolated func rotationEffect(_ angle: Angle, anchor: UnitPoint = .center) -> _ModifierView<Self> {
        _ModifierView(content: self) {
            $0.rotationDegrees = angle.degrees
            $0.transformAnchor = anchor
        }
    }

    func fullScreenCover<CoverContent: View>(
        isPresented: Binding<Bool>,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder content: @escaping @MainActor () -> CoverContent
    ) -> _SheetPresentationView<Self, CoverContent> {
        _SheetPresentationView(
            content: self, isPresented: isPresented, onDismiss: onDismiss, sheetContent: content, coversWindow: true
        )
    }

    func fullScreenCover<Item: Identifiable, CoverContent: View>(
        item: Binding<Item?>,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder content: @escaping @MainActor (Item) -> CoverContent
    ) -> _SheetItemPresentationView<Self, Item, CoverContent> {
        _SheetItemPresentationView(content: self, item: item, onDismiss: onDismiss, sheetContent: content, coversWindow: true)
    }

    /// The page has no Back button. The system's Back on Android, and Escape on Linux, still go back.
    nonisolated func navigationBarBackButtonHidden(_ hidesBackButton: Bool = true) -> _ModifierView<Self> {
        return _ModifierView(content: self) { $0.hidesBackButton = hidesBackButton }
    }

    nonisolated func navigationBarHidden(_ hidden: Bool) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.navigationBarHidden = hidden }
    }

    nonisolated func toolbarTitleDisplayMode(_ mode: ToolbarTitleDisplayMode) -> _ModifierView<Self> {
        _ModifierView(content: self) { if mode != .automatic { $0.hasLargeTitle = mode == .large } }
    }

    nonisolated func layoutPriority(_ value: Double) -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.layoutPriority = value }
    }

    nonisolated func tableColumnHeaders(_ visibility: Visibility) -> some View {
        return transformEnvironment(\.hidesColumnHeaders) { $0 = visibility == .hidden }
    }

    nonisolated func tableStyle<S: TableStyle>(_ style: S) -> some View {
        return transformEnvironment(\.rowStyle) {
            $0.isBordered = style._isBordered
            if let alternates = style._alternatesRows { $0.alternates = alternates }
        }
    }

    /// In lists and tables.
    nonisolated func alternatingRowBackgrounds(_ behavior: AlternatingRowBackgroundBehavior = .enabled) -> some View {
        return transformEnvironment(\.rowStyle) { $0.alternates = behavior.alternates }
    }

    nonisolated func blur(radius: CGFloat, opaque: Bool = false) -> _ModifierView<Self> {
        _ = opaque
        return _ModifierView(content: self) { $0.blurRadius = max(0, Double(radius)) }
    }

    nonisolated func compositingGroup() -> _ModifierView<Self> {
        _ModifierView(content: self) { $0.isDrawnAsOne = true }
    }

    /// Hosts draw with the graphics processor already.
    nonisolated func drawingGroup(opaque: Bool = false, colorMode: ColorRenderingMode = .nonLinear) -> _ModifierView<Self> {
        _ = (opaque, colorMode)
        return compositingGroup()
    }

    /// Vibrates when `trigger` changes. Computers do not vibrate.
    func sensoryFeedback<T: Equatable>(_ feedback: SensoryFeedback, trigger: T) -> some View {
        _SensoryFeedbackView(content: self, trigger: trigger, feedback: { _, _ in feedback })
    }

    func sensoryFeedback<T: Equatable>(
        _ feedback: SensoryFeedback,
        trigger: T,
        condition: @escaping @MainActor (_ oldValue: T, _ newValue: T) -> Bool
    ) -> some View {
        _SensoryFeedbackView(content: self, trigger: trigger, feedback: { condition($0, $1) ? feedback : nil })
    }

    func sensoryFeedback<T: Equatable>(
        trigger: T,
        _ feedback: @escaping @MainActor (_ oldValue: T, _ newValue: T) -> SensoryFeedback?
    ) -> some View {
        _SensoryFeedbackView(content: self, trigger: trigger, feedback: feedback)
    }

    func sensoryFeedback<T: Equatable>(trigger: T, _ feedback: @escaping @MainActor () -> SensoryFeedback?) -> some View {
        _SensoryFeedbackView(content: self, trigger: trigger, feedback: { _, _ in feedback() })
    }

    /// `.disabled`: a menu stays open when one of these buttons or toggles in it is chosen.
    nonisolated func menuActionDismissBehavior(_ behavior: MenuActionDismissBehavior) -> some View {
        #if os(Linux)
        if behavior == .disabled { _hasNoEffectYet() }
        #endif
        return transformEnvironment(\.inheritedStyles.keepsMenuOpen) { $0 = behavior == .disabled ? true : nil }
    }

    /// What `.background` as a style is in this view: of a gradient, its first color.
    nonisolated func backgroundStyle<S: ShapeStyle>(_ style: S) -> some View {
        transformEnvironment(\.backgroundStyleColor) { $0 = style._resolvedColorValue }
    }

    /// Outside of the file modifiers it is for. Android's dialogs always use their own words.
    nonisolated func fileDialogConfirmationLabel(_ label: Text?) -> some View {
        transformEnvironment(\.fileDialogLabels) { if let label { $0.confirmation = label.content } }
    }

    @_disfavoredOverload
    nonisolated func fileDialogConfirmationLabel(_ label: String) -> some View {
        transformEnvironment(\.fileDialogLabels) { $0.confirmation = label }
    }

    /// Outside of the file modifiers it is for. The title of the dialog on Linux and Windows; Android's has none.
    @_disfavoredOverload
    nonisolated func fileDialogMessage(_ message: String) -> some View {
        transformEnvironment(\.fileDialogLabels) { $0.message = message }
    }

    nonisolated func fileDialogMessage(_ message: Text?) -> some View {
        transformEnvironment(\.fileDialogLabels) { if let message { $0.message = message.content } }
    }

    nonisolated func accessibilityInputLabels(_ inputLabels: [String]) -> Self {
        _ = inputLabels
        _hasNoEffectYet()
        return self
    }

    nonisolated func focusSection() -> _ModifierView<Self> {
        #if !os(Android)
        _hasNoEffectYet()
        #endif
        return _ModifierView(content: self) { $0.isFocusSection = true }
    }

    /// How much the badges of rows stand out. On Windows an increased one is red, and a decreased one gray.
    nonisolated func badgeProminence(_ prominence: BadgeProminence) -> some View {
        transformEnvironment(\.badgeProminence) { $0 = prominence }
    }
}

private struct BadgeProminenceKey: EnvironmentKey {
    static var defaultValue: BadgeProminence? { nil }
}

public extension EnvironmentValues {
    internal(set) var badgeProminence: BadgeProminence? {
        get { self[BadgeProminenceKey.self] }
        set { self[BadgeProminenceKey.self] = newValue }
    }
}

public extension Scene {
    /// `.hiddenTitleBar` lets the content use the title bar's room, below the window's buttons; `.plain` leaves
    /// out both. A navigation's own bar stays, which on Linux has the window's buttons in it.
    func windowStyle<S: WindowStyle>(_ style: S) -> some Scene {
        let titleBar = style.titleBar
        #if os(Android)
        if titleBar != .shown { _hasNoEffectYet() }
        #endif
        return _EnvironmentScene(content: self) { $0.hostWindow?.sceneStyle.titleBar = titleBar }
    }
}

struct _SensoryFeedbackView<Content: View, Trigger: Equatable>: View {
    let content: Content
    let trigger: Trigger
    let feedback: @MainActor (Trigger, Trigger) -> SensoryFeedback?
    @State private var latest: SensoryFeedbackRequest? = nil

    var body: some View {
        _ModifierView(content: content.onChange(of: trigger, initial: false) { old, new in
            guard let kind = feedback(old, new) else { return }
            latest = SensoryFeedbackRequest(kind: kind, number: (latest?.number ?? 0) + 1)
        }) { [latest] in
            if let latest { $0.sensoryFeedback = latest }
        }
    }
}

/// A host performs the feedback when `number` changes.
package struct SensoryFeedbackRequest: Equatable, Hashable, Sendable {
    public var kind: SensoryFeedback
    public var number: Int
}
