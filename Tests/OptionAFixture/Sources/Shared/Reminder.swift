import Foundation
import UserNotifications

/// As an app that only knows Apple's platforms plans one.
public func remind(_ text: String, at time: DateComponents) async throws {
    let center = UNUserNotificationCenter.current()
    guard try await center.requestAuthorization(options: [.alert, .sound]) else { return }
    let content = UNMutableNotificationContent()
    content.title = text
    content.sound = .default
    let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
    try await center.add(UNNotificationRequest(identifier: text, content: content, trigger: trigger))
}
