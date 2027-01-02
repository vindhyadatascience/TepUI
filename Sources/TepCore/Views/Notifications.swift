// What a host does for the module UserNotifications, which has Apple's names for it.

import Foundation

/// A notification as a host gets it.
package struct TepNotification: Codable, Equatable, Sendable {
    public struct Action: Codable, Equatable, Sendable {
        public var id: String
        public var title: String
        /// Whether it opens the app.
        public var opensApp = false
        public var isDestructive = false
        /// For an answer that is typed: the text in the empty field.
        public var placeholder: String?

        public init(id: String, title: String, opensApp: Bool = false, isDestructive: Bool = false, placeholder: String? = nil) {
            (self.id, self.title, self.opensApp, self.isDestructive, self.placeholder) = (id, title, opensApp, isDestructive, placeholder)
        }
    }

    /// How often one that repeats comes again. A host adds it to the date before, by the calendar of the device.
    public enum Interval: Codable, Equatable, Sendable {
        case seconds(Double)
        case hour, day, week, month, year

        public func next(after date: Date) -> Date {
            let part: Calendar.Component
            switch self {
            case .seconds(let seconds): return date.addingTimeInterval(seconds)
            case .hour: part = .hour
            case .day: part = .day
            case .week: part = .weekOfYear
            case .month: part = .month
            case .year: part = .year
            }
            return Calendar.current.date(byAdding: part, value: 1, to: date) ?? date.addingTimeInterval(86_400)
        }
    }

    public var id: String
    public var title = ""
    public var subtitle = ""
    public var body = ""
    public var hasSound = false
    /// Shown without a sound or a banner.
    public var isQuiet = false
    public var thread = ""
    public var actions: [Action] = []
    /// Whether the app wants to hear that it was closed.
    public var tellsDismissal = false
    /// `nil`: now.
    public var date: Date?
    public var every: Interval?

    public init(id: String) { self.id = id }
}

package enum TepNotificationAccess: String, Codable, Sendable {
    case notDetermined, denied, authorized
}

@MainActor
package protocol TepNotificationHost: AnyObject {
    var access: TepNotificationAccess { get }
    /// Asks the person, if the system does that.
    func requestAccess(_ answer: @escaping @MainActor (Bool) -> Void)
    /// Whether the person is looking at the app.
    var isAppActive: Bool { get }
    func show(_ notification: TepNotification)
    /// For later, in place of one with the same name. If the app is active then, the host calls `TepPlatformNotifications.due` and shows nothing.
    func schedule(_ notification: TepNotification)
    func cancel(_ ids: [String])
    /// Takes them from the system's list.
    func withdraw(_ ids: [String])
    func setBadge(_ count: Int)
    /// Whether the system itself plans, so that they also come while the app isn't running.
    var plansWithoutApp: Bool { get }
}

@MainActor
package enum TepPlatformNotifications {
    public enum Event: Equatable, Sendable {
        /// There is a host now.
        case ready
        /// Its time has come, and the app is there to say what happens.
        case due(String)
        /// The person opened it (no action), chose an action, or closed it.
        case answered(String, action: String?, text: String?)
        case dismissed(String)
    }

    /// `nil` where a system has none.
    public static var host: (any TepNotificationHost)? {
        didSet { if host != nil { send(.ready) } }
    }
    /// One that starts the app comes before anyone listens.
    private static var waiting: [Event] = []
    public static var onEvent: (@MainActor (Event) -> Void)? {
        didSet {
            guard let onEvent else { return }
            let events = waiting
            waiting = []
            events.forEach(onEvent)
        }
    }

    public static func send(_ event: Event) {
        if let onEvent { onEvent(event) } else { waiting.append(event) }
    }
}
