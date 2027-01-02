import Foundation
import TepCore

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

@MainActor
final class AndroidNotifications: TepNotificationHost {
    private(set) var access: TepNotificationAccess
    /// The app starts in front.
    private(set) var isAppActive = true
    private var waiting: [@MainActor (Bool) -> Void] = []
    private let send: @MainActor (WireNotificationCommand) -> Void

    init(access: TepNotificationAccess, send: @escaping @MainActor (WireNotificationCommand) -> Void) {
        (self.access, self.send) = (access, send)
    }

    /// The person may change it in the settings while the app is away.
    func hostTells(access: TepNotificationAccess, isActive: Bool) {
        (self.access, isAppActive) = (access, isActive)
        guard access != .notDetermined else { return }
        let answers = waiting
        waiting = []
        for answer in answers { answer(access == .authorized) }
    }

    func requestAccess(_ answer: @escaping @MainActor (Bool) -> Void) {
        waiting.append(answer)
        if waiting.count == 1 { send(WireNotificationCommand(action: .ask)) }
    }

    /// The host keeps them in a file, and Android wakes it.
    var plansWithoutApp: Bool { true }
    /// More than a year of days, for an app that nobody opens.
    var mostDates: Int { 400 }

    func show(_ notification: TepNotification) { send(WireNotificationCommand(action: .show, notification: .init(notification))) }
    func schedule(_ notification: TepNotification) { send(WireNotificationCommand(action: .schedule, notification: .init(notification))) }
    func cancel(_ ids: [String]) { send(WireNotificationCommand(action: .cancel, ids: ids)) }
    func withdraw(_ ids: [String]) { send(WireNotificationCommand(action: .withdraw, ids: ids)) }
    /// Android shows a dot by itself while there is a notification.
    func setBadge(_ count: Int) {}
}
