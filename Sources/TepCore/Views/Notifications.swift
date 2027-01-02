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

    public var id: String
    public var title = ""
    public var subtitle = ""
    public var body = ""
    public var hasSound = false
    /// Shown without a sound or a banner.
    public var isQuiet = false
    public var thread = ""
    public var actions: [Action] = []
    /// Whether the app wants to hear that it was closed. Not every system tells.
    public var tellsDismissal = false
    /// When it comes; none: now. Of one that repeats, the next ones, as many as the host plans.
    public var dates: [Date] = []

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
    /// For its `dates`, in place of one with the same name. If the app is active then, the host calls `TepPlatformNotifications.due` and shows nothing.
    func schedule(_ notification: TepNotification)
    func cancel(_ ids: [String])
    /// Takes them from the system's list.
    func withdraw(_ ids: [String])
    func setBadge(_ count: Int)
    /// Whether the system itself plans, so that they also come while the app isn't running.
    var plansWithoutApp: Bool { get }
    /// How many dates it wants of one that repeats. It gets new ones when the app starts, and after each `due`.
    var mostDates: Int { get }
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
