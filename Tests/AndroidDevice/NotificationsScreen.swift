import SwiftUI
#if !os(iOS) && !os(macOS)
import UserNotifications

/// Asks, plans, shows and hears what the person did.
struct NotificationsScreen: View {
    @State private var access = "asking"
    @State private var planned = 0
    @StateObject private var listener = NotificationListener()

    var body: some View {
        VStack {
            Text("access \(access)")
            Text("planned \(planned)")
            Text("presented \(listener.presented)")
            Text("answered \(listener.answered)")
            Button("Ask") { Task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]); await look() } }
            Button("Soon") { plan("soon", after: 2) }
            Button("Later") { plan("later", after: 8) }
            Button("Much later") { plan("much", after: 3000) }
            Button("Forget") {
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["much"])
                Task { await look() }
            }
        }
        .task {
            UNUserNotificationCenter.current().delegate = listener
            UNUserNotificationCenter.current().setNotificationCategories([
                UNNotificationCategory(identifier: "plant", actions: [UNNotificationAction(identifier: "done", title: "Watered")], intentIdentifiers: []),
            ])
            await look()
        }
    }

    private func look() async {
        access = switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized: "yes"
        case .denied: "no"
        default: "open"
        }
        planned = await UNUserNotificationCenter.current().pendingNotificationRequests().count
    }

    private func plan(_ id: String, after seconds: Double) {
        let content = UNMutableNotificationContent()
        content.title = "The plant, \(id)"
        content.body = "It wants water."
        content.sound = .default
        content.categoryIdentifier = "plant"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        Task {
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            await look()
        }
    }
}

@MainActor
final class NotificationListener: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var presented = "nothing"
    @Published var answered = "nothing"

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        presented = notification.request.identifier
        return []
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        answered = "\(response.notification.request.identifier) \(response.actionIdentifier == UNNotificationDefaultActionIdentifier ? "opened" : response.actionIdentifier)"
    }
}
#endif
