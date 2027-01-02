// What the app has planned and shown, kept with its preferences: a notification may start the app again that made it.

import Foundation

struct NotificationRecord: Codable {
    var id: String
    var title = "", subtitle = "", body = "", category = "", thread = ""
    var badge: Int?
    var hasSound = false
    var level: UInt = 1
    var info: Data?
    /// When it comes, or came, for the first time.
    var date: Date
    var isPlanned: Bool
    var seconds: Double?
    var parts: DateComponents?
    var repeats = false

    init(_ request: UNNotificationRequest, due: Date?) {
        let content = request.content
        (id, title, subtitle, body) = (request.identifier, content.title, content.subtitle, content.body)
        (category, thread, badge) = (content.categoryIdentifier, content.threadIdentifier, content.badge?.intValue)
        (hasSound, level) = (content.sound != nil, content.interruptionLevel.rawValue)
        let values = Dictionary(content.userInfo.compactMap { key, value in (key as? String).map { ($0, value) } }, uniquingKeysWith: { $1 })
        info = values.isEmpty ? nil : try? PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)
        (date, isPlanned) = (due ?? Date(), due != nil)
        (seconds, parts) = (
            (request.trigger as? UNTimeIntervalNotificationTrigger)?.timeInterval,
            (request.trigger as? UNCalendarNotificationTrigger)?.dateComponents
        )
        repeats = request.trigger?.repeats == true
    }

    var request: UNNotificationRequest {
        let content = UNMutableNotificationContent()
        (content.title, content.subtitle, content.body) = (title, subtitle, body)
        (content.categoryIdentifier, content.threadIdentifier, content.badge) = (category, thread, badge.map { NSNumber(value: $0) })
        content.sound = hasSound ? .default : nil
        content.interruptionLevel = UNNotificationInterruptionLevel(rawValue: level) ?? .active
        if let info, let values = try? PropertyListSerialization.propertyList(from: info, format: nil) as? [String: Any] {
            content.userInfo = Dictionary(uniqueKeysWithValues: values.map { (AnyHashable($0.key), $0.value) })
        }
        let trigger: UNNotificationTrigger? = if let seconds {
            UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: repeats)
        } else { parts.map { UNCalendarNotificationTrigger(dateMatching: $0, repeats: repeats) } }
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }

    var notification: UNNotification { UNNotification(date: date, request: request) }
}

@MainActor
final class NotificationRecords {
    private static let key = "dev.tepui.notifications"
    /// More than anyone has on screen. The oldest go first.
    private static let most = 100
    private var all: [NotificationRecord]

    init() {
        all = UserDefaults.standard.data(forKey: Self.key).flatMap { try? JSONDecoder().decode([NotificationRecord].self, from: $0) } ?? []
    }

    private func save() { UserDefaults.standard.set(try? JSONEncoder().encode(all), forKey: Self.key) }

    /// Those whose time hasn't come. One that repeats always stays.
    var pending: [NotificationRecord] { all.filter { $0.isPlanned && ($0.repeats || $0.date > Date()) } }
    var delivered: [NotificationRecord] { all.filter { $0.date <= Date() } }
    /// Planned once, for a time that is over, and nothing was heard of them.
    var missed: [NotificationRecord] { all.filter { $0.isPlanned && !$0.repeats && $0.date <= Date() } }

    func cameLate(_ ids: [String]) {
        for index in all.indices where ids.contains(all[index].id) && !all[index].repeats { all[index].isPlanned = false }
        save()
    }

    func keep(_ request: UNNotificationRequest, due: Date?) {
        all.removeAll { $0.id == request.identifier }
        all.append(NotificationRecord(request, due: due))
        let old = delivered.filter { !$0.repeats }.dropLast(Self.most).map(\.id)
        all.removeAll { old.contains($0.id) }
        save()
    }

    func cancel(_ ids: [String]) {
        let pending = Set(pending.map(\.id))
        all.removeAll { ids.contains($0.id) && pending.contains($0.id) }
        save()
    }

    /// One that repeats is still to come.
    func withdraw(_ ids: [String]) {
        all.removeAll { ids.contains($0.id) && !$0.repeats && $0.date <= Date() }
        save()
    }

    func request(_ id: String) -> UNNotificationRequest? { all.first { $0.id == id }?.request }
    func notification(_ id: String) -> UNNotification? { all.first { $0.id == id }?.notification }
}
