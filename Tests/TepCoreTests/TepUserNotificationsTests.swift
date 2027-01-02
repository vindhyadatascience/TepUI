#if canImport(Testing)
import Foundation
import Testing
@testable import TepCore
@testable import TepUserNotifications
import TepWinUI

@MainActor
private final class MemoryHost: TepNotificationHost {
    var access = TepNotificationAccess.authorized
    var isAppActive = false
    var answer = true
    var plansWithoutApp = true
    var mostDates = 4
    private(set) var shown: [TepNotification] = []
    private(set) var planned: [TepNotification] = []
    private(set) var canceled: [String] = []
    private(set) var withdrawn: [String] = []
    private(set) var badge: Int?

    func requestAccess(_ answer: @escaping @MainActor (Bool) -> Void) {
        access = self.answer ? .authorized : .denied
        answer(self.answer)
    }
    func show(_ notification: TepNotification) { shown.append(notification) }
    func schedule(_ notification: TepNotification) { planned.append(notification) }
    func cancel(_ ids: [String]) { canceled += ids }
    func withdraw(_ ids: [String]) { withdrawn += ids }
    func setBadge(_ count: Int) { badge = count }
}

/// With completion handlers.
private final class OldDelegate: NSObject, UNUserNotificationCenterDelegate {
    var options: UNNotificationPresentationOptions = []
    private(set) var responses: [UNNotificationResponse] = []
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) { completionHandler(options) }
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        responses.append(response)
        completionHandler()
    }
}

/// With `async`.
@MainActor
private final class NewDelegate: NSObject, @MainActor UNUserNotificationCenterDelegate {
    private(set) var answers: [String] = []
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        answers.append(response.notification.request.content.userInfo["page"] as? String ?? "")
    }
}

@Suite("UserNotifications", .serialized)
@MainActor
final class TepUserNotificationsTests {
    private let host = MemoryHost()

    init() {
        UserDefaults.standard.removeObject(forKey: "dev.tepui.notifications")
        TepPlatformNotifications.onEvent = nil
        TepPlatformNotifications.host = host
    }

    deinit {
        UserDefaults.standard.removeObject(forKey: "dev.tepui.notifications")
        Task { @MainActor in (TepPlatformNotifications.host, TepPlatformNotifications.onEvent) = (nil, nil) }
    }

    private func content(_ title: String, category: String = "") -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        (content.title, content.body, content.sound, content.categoryIdentifier) = (title, "Text", .default, category)
        content.userInfo = ["page": "apples", "count": 3]
        return content
    }

    private func settle() async { for _ in 0..<20 { await Task.yield() } }

    @Test("Without permission nothing is added, and the app hears why")
    func permission() async throws {
        let center = UNUserNotificationCenter()
        (host.access, host.answer) = (.notDetermined, false)
        #expect(await center.notificationSettings().authorizationStatus == .notDetermined)
        let isAllowed = try await center.requestAuthorization(options: [.alert, .sound])
        #expect(!isAllowed)
        #expect(await center.notificationSettings().authorizationStatus == .denied)
        await #expect(throws: UNError(.notificationsNotAllowed)) {
            try await center.add(UNNotificationRequest(identifier: "a", content: self.content("A"), trigger: nil))
        }
        #expect(host.shown.isEmpty)
        TepPlatformNotifications.host = nil
        #expect(await center.notificationSettings().authorizationStatus == .denied)
    }

    @Test("One without a trigger shows at once, with the buttons of its category")
    func now() async throws {
        let center = UNUserNotificationCenter()
        center.setNotificationCategories([UNNotificationCategory(identifier: "fruit", actions: [
            UNNotificationAction(identifier: "eat", title: "Eat", options: [.foreground]),
            UNTextInputNotificationAction(identifier: "say", title: "Say", textInputButtonTitle: "Send", textInputPlaceholder: "Words"),
        ], intentIdentifiers: [], options: [.customDismissAction])])
        try await center.add(UNNotificationRequest(identifier: "a", content: content("A", category: "fruit"), trigger: nil))
        let shown = try #require(host.shown.first)
        #expect(shown.title == "A" && shown.hasSound && shown.tellsDismissal && shown.dates.isEmpty)
        #expect(shown.actions.map(\.id) == ["eat", "say"] && shown.actions.map(\.opensApp) == [true, false] && shown.actions[1].placeholder == "Words")
        #expect(await center.deliveredNotifications().map(\.request.identifier) == ["a"])
        #expect(await center.pendingNotificationRequests().isEmpty)
    }

    @Test("In front of the person, the delegate decides")
    func active() async throws {
        let center = UNUserNotificationCenter(), delegate = OldDelegate()
        host.isAppActive = true
        try await center.add(UNNotificationRequest(identifier: "a", content: content("A"), trigger: nil))
        center.delegate = delegate
        try await center.add(UNNotificationRequest(identifier: "b", content: content("B"), trigger: nil))
        await settle()
        #expect(host.shown.isEmpty)
        delegate.options = [.list]
        try await center.add(UNNotificationRequest(identifier: "c", content: content("C"), trigger: nil))
        await settle()
        #expect(host.shown.map(\.id) == ["c"] && host.shown.first?.isQuiet == true && host.shown.first?.hasSound == false)
    }

    @Test("Planned ones have a date, come again as their parts say, and can be taken back")
    func planned() async throws {
        let center = UNUserNotificationCenter()
        try await center.add(UNNotificationRequest(
            identifier: "soon", content: content("A"), trigger: UNTimeIntervalNotificationTrigger(timeInterval: 300, repeats: false)
        ))
        let days: [(DateComponents, Int)] = [
            (DateComponents(hour: 9), 4), (DateComponents(hour: 9, weekday: 2), 4), (DateComponents(day: 3, hour: 9), 4),
            (DateComponents(month: 5, day: 1), 4), (DateComponents(minute: 30), 4), (DateComponents(year: 2099, month: 1, day: 1), 1),
        ]
        for (index, day) in days.enumerated() {
            let trigger = UNCalendarNotificationTrigger(dateMatching: day.0, repeats: true)
            try await center.add(UNNotificationRequest(identifier: "\(index)", content: content("B"), trigger: trigger))
            let dates = try #require(host.planned.last?.dates)
            #expect(dates.count == day.1 && dates == Set(dates).sorted() && dates[0] > Date())
            #expect(dates.allSatisfy { Calendar.current.date($0, matchesComponents: day.0) })
        }
        #expect(abs(try #require(host.planned.first?.dates.first).timeIntervalSinceNow - 300) < 5 && host.planned.first?.dates.count == 1)
        center.removePendingNotificationRequests(withIdentifiers: ["soon", "0"])
        await settle()
        #expect(host.canceled == ["soon", "0"])
        #expect(await center.pendingNotificationRequests().map(\.identifier) == ["1", "2", "3", "4", "5"])
        await #expect(throws: UNError(.notificationInvalidNoDate)) {
            let past = UNCalendarNotificationTrigger(dateMatching: DateComponents(year: 2001, month: 1, day: 1), repeats: false)
            try await center.add(UNNotificationRequest(identifier: "past", content: self.content("C"), trigger: past))
        }
    }

    @Test("The answer that starts the app again reaches it, with what it had put in")
    func answer() async throws {
        try await UNUserNotificationCenter().add(UNNotificationRequest(identifier: "a", content: content("A"), trigger: nil))
        // Another run of the app: the host is quicker than the delegate.
        TepPlatformNotifications.onEvent = nil
        TepPlatformNotifications.send(.answered("a", action: "say", text: "Hello"))
        let center = UNUserNotificationCenter(), delegate = OldDelegate()
        center.delegate = delegate
        await settle()
        let response = try #require(delegate.responses.first as? UNTextInputNotificationResponse)
        #expect(response.userText == "Hello" && response.actionIdentifier == "say")
        let content = response.notification.request.content
        #expect(content.title == "A" && content.userInfo["page"] as? String == "apples" && content.userInfo["count"] as? Int == 3)
        #expect(await center.deliveredNotifications().isEmpty)
    }

    @Test("Where only the app plans, it plans again when it starts, and shows what it missed")
    func planAgain() async throws {
        let first = UNUserNotificationCenter()
        for (name, trigger) in [
            ("missed", UNTimeIntervalNotificationTrigger(timeInterval: 0.01, repeats: false)),
            ("later", UNTimeIntervalNotificationTrigger(timeInterval: 500, repeats: false)),
            ("daily", UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: 9), repeats: true)),
        ] as [(String, UNNotificationTrigger)] {
            try await first.add(UNNotificationRequest(identifier: name, content: content(name), trigger: trigger))
        }
        try await Task.sleep(for: .milliseconds(30))
        let plans = host.planned.count
        TepPlatformNotifications.onEvent = nil
        TepPlatformNotifications.host = nil
        host.plansWithoutApp = false
        // The delegate is there before the first window, which brings the host.
        let second = UNUserNotificationCenter(), delegate = OldDelegate()
        second.delegate = delegate
        TepPlatformNotifications.host = host
        await settle()
        #expect(host.planned.dropFirst(plans).map(\.id) == ["later", "daily"] && host.shown.map(\.id) == ["missed"])
        // Only once.
        TepPlatformNotifications.onEvent = nil
        let third = UNUserNotificationCenter()
        third.delegate = delegate
        TepPlatformNotifications.host = host
        await settle()
        #expect(host.shown.count == 1)
        // A system that plans has the others still, and needs only more dates.
        host.plansWithoutApp = true
        let before = host.planned.count
        TepPlatformNotifications.host = host
        #expect(host.planned.dropFirst(before).map(\.id) == ["daily"])
    }

    @Test("A day that a month lacks moves once, not for good")
    func shortMonths() throws {
        let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(day: 31, hour: 9), repeats: true)
        var date = try #require(Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 5))), days: [[Int]] = []
        for _ in 0..<5 {
            date = try #require(trigger.next(after: date))
            let parts = Calendar.current.dateComponents([.month, .day, .hour], from: date)
            days.append([parts.month ?? 0, parts.day ?? 0, parts.hour ?? 0])
        }
        // Apple's trigger gives the same.
        #expect(days == [[1, 31, 9], [3, 1, 9], [3, 31, 9], [5, 1, 9], [5, 31, 9]])
    }

    @Test("A time that the clock skips in spring moves once, not for good")
    func summerTime() throws {
        var parts = DateComponents(hour: 2, minute: 30)
        parts.timeZone = TimeZone(identifier: "America/New_York")
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(parts.timeZone)
        var date = try #require(calendar.date(from: DateComponents(year: 2027, month: 3, day: 12, hour: 12))), hours: [Int] = []
        for _ in 0..<4 {
            date = try #require(trigger.next(after: date))
            hours.append(calendar.component(.hour, from: date))
        }
        #expect(hours == [2, 3, 2, 2])
    }

    @Test("A delegate with async functions hears the same")
    func modernDelegate() async throws {
        let center = UNUserNotificationCenter(), delegate = NewDelegate()
        center.delegate = delegate
        host.isAppActive = true
        try await center.add(UNNotificationRequest(
            identifier: "a", content: content("A"), trigger: UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: true)
        ))
        TepPlatformNotifications.send(.due("a"))
        await settle()
        #expect(host.shown.map(\.id) == ["a"] && host.shown.first?.isQuiet == false)
        TepPlatformNotifications.send(.answered("a", action: nil, text: nil))
        await settle()
        #expect(delegate.answers == ["apples"])
        // It comes again, so it is still planned, and the host has got new dates.
        #expect(host.planned.map(\.dates.count) == [4, 4])
        #expect(await center.pendingNotificationRequests().count == 1)
    }

    @Test("A host in another language gets commands, and its answer goes to everyone who asked")
    func wire() throws {
        var sent: [WireNotificationCommand] = [], answers: [Bool] = []
        let host = WireNotifications(access: .notDetermined, mostDates: 7) { sent.append($0) }
        host.requestAccess { answers.append($0) }
        host.requestAccess { answers.append($0) }
        #expect(sent == [WireNotificationCommand(action: .ask)])
        host.hostTells(access: .notDetermined, isActive: false)
        #expect(answers.isEmpty && !host.isAppActive)
        host.hostTells(access: .authorized, isActive: true)
        #expect(answers == [true, true] && host.isAppActive && host.mostDates == 7)
        var notification = TepNotification(id: "a")
        notification.dates = [Date(timeIntervalSince1970: 1.5)]
        host.schedule(notification)
        host.cancel(["a"])
        #expect(sent.map(\.action) == [.ask, .schedule, .cancel])
        #expect(sent[1].notification?.dates == [1500] && sent[2].ids == ["a"])
        let command = TepWinUISessionRegistry.AuxiliaryWindowCommand(action: "notification", notification: sent[1])
        let json = try #require(String(data: JSONEncoder().encode(command), encoding: .utf8))
        #expect(json.contains(#""action":"schedule""#) && json.contains(#""dates":[1500]"#))
    }
}
#endif
