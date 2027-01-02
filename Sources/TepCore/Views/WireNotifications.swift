import Foundation

/// What the host does about notifications, as it crosses over.
package struct WireNotificationCommand: Codable, Equatable, Sendable {
    /// Dates in milliseconds since 1970.
    public struct Content: Codable, Equatable, Sendable {
        public let id, title, subtitle, body, thread: String
        public let hasSound, isQuiet, tellsDismissal: Bool
        public let actions: [TepNotification.Action]
        public let dates: [Int64]

        init(_ it: TepNotification) {
            (id, title, subtitle, body, thread) = (it.id, it.title, it.subtitle, it.body, it.thread)
            (hasSound, isQuiet, tellsDismissal, actions) = (it.hasSound, it.isQuiet, it.tellsDismissal, it.actions)
            dates = it.dates.map { Int64(($0.timeIntervalSince1970 * 1000).rounded()) }
        }
    }

    public enum Action: String, Codable, Sendable { case ask, show, schedule, cancel, withdraw }

    public let action: Action
    public var notification: Content?
    public var ids: [String]?
}

/// For a host in another language, which gets commands and tells how things are.
@MainActor
package final class WireNotifications: TepNotificationHost {
    public private(set) var access: TepNotificationAccess
    /// The app starts in front.
    public private(set) var isAppActive = true
    private var waiting: [@MainActor (Bool) -> Void] = []
    private let send: @MainActor (WireNotificationCommand) -> Void

    public init(access: TepNotificationAccess, mostDates: Int, send: @escaping @MainActor (WireNotificationCommand) -> Void) {
        (self.access, self.mostDates, self.send) = (access, mostDates, send)
    }

    /// The person may change it in the settings while the app is away.
    public func hostTells(access: TepNotificationAccess, isActive: Bool) {
        (self.access, isAppActive) = (access, isActive)
        guard access != .notDetermined else { return }
        let answers = waiting
        waiting = []
        for answer in answers { answer(access == .authorized) }
    }

    public func requestAccess(_ answer: @escaping @MainActor (Bool) -> Void) {
        waiting.append(answer)
        if waiting.count == 1 { send(WireNotificationCommand(action: .ask)) }
    }

    /// Android wakes the host for them, and Windows has a list of its own.
    public var plansWithoutApp: Bool { true }
    public let mostDates: Int

    public func show(_ notification: TepNotification) { send(WireNotificationCommand(action: .show, notification: .init(notification))) }
    public func schedule(_ notification: TepNotification) { send(WireNotificationCommand(action: .schedule, notification: .init(notification))) }
    public func cancel(_ ids: [String]) { send(WireNotificationCommand(action: .cancel, ids: ids)) }
    public func withdraw(_ ids: [String]) { send(WireNotificationCommand(action: .withdraw, ids: ids)) }
    /// Android shows a dot by itself while there is a notification. Windows has badges only for apps in a package.
    public func setBadge(_ count: Int) {}
}
