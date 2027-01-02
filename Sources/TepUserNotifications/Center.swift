// UNUserNotificationCenter: what is planned, what is shown, and what the person did with it. Hosts only show, plan and cancel.

import Foundation
import TepCore

public protocol UNUserNotificationCenterDelegate: AnyObject {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    )
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void
    )
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async
    func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?)
}

/// An app has one of the two forms of each. The center calls the first, which goes on to the second.
extension UNUserNotificationCenterDelegate {
    public func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        nonisolated(unsafe) let (delegate, done) = (self, completionHandler)
        Task { @MainActor in done(await delegate.userNotificationCenter(center, willPresent: notification)) }
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { [] }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        nonisolated(unsafe) let (delegate, done) = (self, completionHandler)
        Task { @MainActor in
            await delegate.userNotificationCenter(center, didReceive: response)
            done()
        }
    }

    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {}
    public func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?) {}
}

public final class UNUserNotificationCenter: NSObject, @unchecked Sendable {
    private static let shared = UNUserNotificationCenter()
    public static func current() -> UNUserNotificationCenter { shared }

    /// Set it before the app has started, to hear of the notification that starts it.
    public weak var delegate: (any UNUserNotificationCenterDelegate)? {
        didSet { onMain { $0.listen() } }
    }
    public var supportsContentExtensions: Bool { false }

    @MainActor private var categories: [String: UNNotificationCategory] = [:]
    @MainActor private lazy var records = NotificationRecords()

    override init() {}

    /// The app may call from anywhere. At once on the main thread: what comes next counts on it.
    private func onMain(_ work: @escaping @MainActor (UNUserNotificationCenter) -> Void) {
        if TepUIThread.isMainActorContext { return MainActor.assumeIsolated { work(self) } }
        Task { @MainActor in work(self) }
    }

    // MARK: Permission

    public func requestAuthorization(options: UNAuthorizationOptions = []) async throws -> Bool { await ask() }

    public func requestAuthorization(options: UNAuthorizationOptions = [], completionHandler: @escaping (Bool, (any Error)?) -> Void) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in done(await self.ask(), nil) }
    }

    @MainActor private func ask() async -> Bool {
        guard let host = TepPlatformNotifications.host else { return false }
        switch host.access {
        case .authorized: return true
        case .denied: return false
        case .notDetermined: return await withCheckedContinuation { next in host.requestAccess { next.resume(returning: $0) } }
        }
    }

    @MainActor public func notificationSettings() async -> UNNotificationSettings {
        switch TepPlatformNotifications.host?.access {
        case .authorized: UNNotificationSettings(.authorized)
        case .notDetermined: UNNotificationSettings(.notDetermined)
        case .denied, nil: UNNotificationSettings(.denied)
        }
    }

    public func getNotificationSettings(completionHandler: @escaping (UNNotificationSettings) -> Void) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in done(await self.notificationSettings()) }
    }

    // MARK: Categories

    public func setNotificationCategories(_ categories: Set<UNNotificationCategory>) {
        onMain { $0.categories = Dictionary(categories.map { ($0.identifier, $0) }, uniquingKeysWith: { $1 }) }
    }
    @MainActor public func notificationCategories() async -> Set<UNNotificationCategory> { Set(categories.values) }
    public func getNotificationCategories(completionHandler: @escaping (Set<UNNotificationCategory>) -> Void) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in done(await self.notificationCategories()) }
    }

    // MARK: Requests

    @MainActor public func add(_ request: UNNotificationRequest) async throws {
        listen()
        guard let host = TepPlatformNotifications.host, host.access == .authorized else { throw UNError(.notificationsNotAllowed) }
        guard let trigger = request.trigger else {
            records.keep(request, due: nil)
            return present(request)
        }
        guard let date = trigger.next(after: Date()) else { throw UNError(.notificationInvalidNoDate) }
        records.keep(request, due: date)
        plan(request, from: date)
    }

    /// Each date comes from the trigger: a step from the one before would stay on the 28th after February.
    @MainActor private func plan(_ request: UNNotificationRequest, from first: Date) {
        guard let host = TepPlatformNotifications.host else { return }
        var notification = wire(request)
        notification.dates = [first]
        while request.trigger?.repeats == true, notification.dates.count < host.mostDates,
              let next = request.trigger?.next(after: notification.dates[notification.dates.count - 1]) { notification.dates.append(next) }
        host.schedule(notification)
    }

    public func add(_ request: UNNotificationRequest, withCompletionHandler completionHandler: (((any Error)?) -> Void)? = nil) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in
            do {
                try await self.add(request)
                done?(nil)
            } catch { done?(error) }
        }
    }

    @MainActor public func pendingNotificationRequests() async -> [UNNotificationRequest] { records.pending.map(\.request) }
    @MainActor public func deliveredNotifications() async -> [UNNotification] { records.delivered.map(\.notification) }
    public func getPendingNotificationRequests(completionHandler: @escaping ([UNNotificationRequest]) -> Void) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in done(await self.pendingNotificationRequests()) }
    }
    public func getDeliveredNotifications(completionHandler: @escaping ([UNNotification]) -> Void) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in done(await self.deliveredNotifications()) }
    }

    public func removePendingNotificationRequests(withIdentifiers identifiers: [String]) { onMain { $0.cancel(identifiers) } }
    public func removeAllPendingNotificationRequests() { onMain { $0.cancel($0.records.pending.map(\.id)) } }
    public func removeDeliveredNotifications(withIdentifiers identifiers: [String]) { onMain { $0.withdraw(identifiers) } }
    public func removeAllDeliveredNotifications() { onMain { $0.withdraw($0.records.delivered.map(\.id)) } }

    @MainActor private func cancel(_ ids: [String]) {
        records.cancel(ids)
        TepPlatformNotifications.host?.cancel(ids)
    }

    @MainActor private func withdraw(_ ids: [String]) {
        records.withdraw(ids)
        TepPlatformNotifications.host?.withdraw(ids)
    }

    @MainActor public func setBadgeCount(_ newBadgeCount: Int) async throws { TepPlatformNotifications.host?.setBadge(newBadgeCount) }
    public func setBadgeCount(_ newBadgeCount: Int, withCompletionHandler completionHandler: (((any Error)?) -> Void)? = nil) {
        nonisolated(unsafe) let done = completionHandler
        Task { @MainActor in
            TepPlatformNotifications.host?.setBadge(newBadgeCount)
            done?(nil)
        }
    }

    // MARK: Showing and answers

    /// Shows it now. While the person looks at the app, the delegate decides, and without one nothing shows.
    @MainActor private func present(_ request: UNNotificationRequest) {
        guard let host = TepPlatformNotifications.host else { return }
        var notification = wire(request)
        guard host.isAppActive else {
            if let badge = request.content.badge { host.setBadge(badge.intValue) }
            return host.show(notification)
        }
        delegate?.userNotificationCenter(self, willPresent: UNNotification(date: Date(), request: request)) { options in
            Task { @MainActor in
                if options.contains(.badge), let badge = request.content.badge { host.setBadge(badge.intValue) }
                guard !options.isDisjoint(with: [.banner, .list, .alert]) else { return }
                notification.hasSound = notification.hasSound && options.contains(.sound)
                notification.isQuiet = notification.isQuiet || options.isDisjoint(with: [.banner, .alert])
                host.show(notification)
            }
        }
    }

    @MainActor private func wire(_ request: UNNotificationRequest) -> TepNotification {
        let content = request.content, category = categories[content.categoryIdentifier]
        var result = TepNotification(id: request.identifier)
        (result.title, result.subtitle, result.body, result.thread) = (content.title, content.subtitle, content.body, content.threadIdentifier)
        (result.hasSound, result.isQuiet) = (content.sound != nil, content.interruptionLevel == .passive)
        result.tellsDismissal = category?.options.contains(.customDismissAction) == true
        result.actions = category?.actions.map { action in
            TepNotification.Action(
                id: action.identifier, title: action.title, opensApp: action.options.contains(.foreground),
                isDestructive: action.options.contains(.destructive), placeholder: (action as? UNTextInputNotificationAction)?.textInputPlaceholder
            )
        } ?? []
        return result
    }

    @MainActor private func listen() {
        guard TepPlatformNotifications.onEvent == nil else { return }
        TepPlatformNotifications.onEvent = { [weak self] in self?.receive($0) }
    }

    /// Those that repeat get new dates. A host that plans only while the app runs has forgotten the others too,
    /// and what should have come since then comes now.
    @MainActor private func planAgain() {
        let forgets = TepPlatformNotifications.host?.plansWithoutApp == false
        for record in records.pending where forgets || record.repeats { planAgain(record) }
        guard forgets else { return }
        let missed = records.missed
        for record in missed { present(record.request) }
        records.cameLate(missed.map(\.id))
    }

    @MainActor private func planAgain(_ record: NotificationRecord) {
        let request = record.request
        if let date = record.date > Date() ? record.date : request.trigger?.next(after: Date()) { plan(request, from: date) }
    }

    @MainActor private func receive(_ event: TepPlatformNotifications.Event) {
        switch event {
        case .ready: planAgain()
        case .due(let id):
            guard let request = records.request(id) else { return }
            records.cameLate([id])
            present(request)
            if let record = records.pending.first(where: { $0.id == id }), record.repeats { planAgain(record) }
        case .answered(let id, let action, let text):
            let name = action ?? UNNotificationDefaultActionIdentifier
            respond(id) { if let text { UNTextInputNotificationResponse($0, name, text: text) } else { UNNotificationResponse($0, name) } }
        case .dismissed(let id):
            respond(id) { UNNotificationResponse($0, UNNotificationDismissActionIdentifier) }
        }
    }

    @MainActor private func respond(_ id: String, _ make: (UNNotification) -> UNNotificationResponse) {
        guard let notification = records.notification(id) else { return }
        records.withdraw([id])
        delegate?.userNotificationCenter(self, didReceive: make(notification)) {}
    }
}
