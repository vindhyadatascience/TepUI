#if canImport(CGTK4Adwaita)
import CGTK4Adwaita
import Foundation
import TepCore

/// Shows notifications with GNotification. The desktop keeps no plans, so the app has the clock for them while it runs.
@MainActor
final class GTK4Notifications: TepNotificationHost {
    private var clocks: [String: Task<Void, Never>] = [:]

    static func start() {
        let isReady = tepui_notifications_start { cID, cAction in
            guard let cID, let cAction else { return }
            let (id, chosen) = (String(cString: cID), String(cString: cAction))
            MainActor.assumeIsolated { TepPlatformNotifications.send(.answered(id, action: chosen.isEmpty ? nil : chosen, text: nil)) }
        }
        if isReady != 0 { TepPlatformNotifications.host = GTK4Notifications() }
    }

    static func stop() {
        guard let host = TepPlatformNotifications.host as? GTK4Notifications else { return }
        host.cancel(Array(host.clocks.keys))
        TepPlatformNotifications.host = nil
    }

    /// The person decides in the desktop's settings, and it doesn't tell.
    var access: TepNotificationAccess { .authorized }
    func requestAccess(_ answer: @escaping @MainActor (Bool) -> Void) { answer(true) }
    var isAppActive: Bool { tepui_app_is_active() != 0 }
    var plansWithoutApp: Bool { false }

    func show(_ notification: TepNotification) {
        let body = [notification.subtitle, notification.body].filter { !$0.isEmpty }.joined(separator: "\n")
        // A title is a must.
        let title = notification.title.isEmpty ? ProcessInfo.processInfo.processName : notification.title
        guard let it = tepui_notification_new(notification.id, title, body, notification.isQuiet ? 1 : 0) else { return }
        // There is no field to type in.
        for action in notification.actions where action.placeholder == nil {
            tepui_notification_add_button(it, notification.id, action.title, action.id, action.opensApp ? 1 : 0)
        }
        tepui_notification_send(notification.id, it)
    }

    func schedule(_ notification: TepNotification) {
        clocks[notification.id]?.cancel()
        clocks[notification.id] = Task { [weak self] in
            var date = notification.date ?? Date()
            while true {
                try? await Task.sleep(for: .seconds(max(date.timeIntervalSinceNow, 0)))
                guard !Task.isCancelled else { return }
                // `due` also shows it while another app is in front.
                TepPlatformNotifications.send(.due(notification.id))
                guard let every = notification.every else { break }
                date = every.next(after: date)
            }
            self?.clocks[notification.id] = nil
        }
    }

    func cancel(_ ids: [String]) { for id in ids { clocks.removeValue(forKey: id)?.cancel() } }
    func withdraw(_ ids: [String]) { for id in ids { tepui_notification_withdraw(id) } }
    /// Few desktops have one, each in its own way.
    func setBadge(_ count: Int) {}
}
#endif
