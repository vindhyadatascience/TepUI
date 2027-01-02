// The text settings of a container, as environment values: `@Environment(\.lineLimit)`.

import Foundation

private struct AllowsTighteningKey: EnvironmentKey {
    static var defaultValue: Bool { false }
}

/// The most and the least lines of a text in one number, since the modifiers of all views have room for it.
enum LineLimit {
    /// Apple Watch has numbers of 32 bits.
    private static let half = Int.bitWidth / 2
    static let most = 1 << half - 1

    static func both(least: Int, greatest: Int?) -> Int {
        max(0, least) << half | min(max(0, greatest ?? 0), most)
    }
    static func greatest(_ limit: Int) -> Int? { limit & most == 0 ? nil : limit & most }
    static func least(_ limit: Int) -> Int? { limit >> half == 0 ? nil : limit >> half }
}

public extension EnvironmentValues {
    var allowsTightening: Bool {
        get { self[AllowsTighteningKey.self] }
        set { self[AllowsTighteningKey.self] = newValue }
    }

    var lineLimit: Int? {
        get { inheritedStyles.lineLimit.flatMap(LineLimit.greatest) }
        set { inheritedStyles.lineLimit = newValue }
    }

    var multilineTextAlignment: TextAlignment {
        get { inheritedStyles.textAlignment ?? .leading }
        set { inheritedStyles.textAlignment = newValue }
    }

    var truncationMode: Text.TruncationMode {
        get { inheritedStyles.truncationMode ?? .tail }
        set { inheritedStyles.truncationMode = newValue }
    }

    var minimumScaleFactor: CGFloat {
        get { CGFloat(inheritedStyles.minimumScaleFactor ?? 1) }
        set { inheritedStyles.minimumScaleFactor = Double(newValue) }
    }

    var lineSpacing: CGFloat {
        get { CGFloat(inheritedStyles.lineSpacing ?? 0) }
        set { inheritedStyles.lineSpacing = Double(newValue) }
    }

    var textCase: Text.Case? {
        get { inheritedStyles.textCase ?? nil }
        set { inheritedStyles.textCase = .some(newValue) }
    }
}
