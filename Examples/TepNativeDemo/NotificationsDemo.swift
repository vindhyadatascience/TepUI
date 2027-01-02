#if os(Windows)
import Foundation
import TepCore
import TepUserNotifications
import TepWinUI

/// Asks, plans, shows and hears what the person did. Nothing of it pops up or sounds.
struct TepNotificationsDemoView: View {
    @State private var access = "asking"
    @State private var planned = -1
    @StateObject private var listener = NotificationListener()

    var body: some View {
        VStack {
            Text("access \(access)")
            Text("planned \(planned)")
            Text("presented \(listener.presented)")
            Text("answered \(listener.answered)")
            Button("Ask") { Task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert]); await look() } }
            Button("Soon") { plan("soon & <later>", after: 3) }
            Button("Much later") { plan("much", after: 3000) }
            Button("Forget") {
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["much"])
                Task { await look() }
            }
        }
        .task {
            UNUserNotificationCenter.current().delegate = listener
            UNUserNotificationCenter.current().setNotificationCategories([
                UNNotificationCategory(identifier: "plant", actions: [
                    UNNotificationAction(identifier: "done", title: "Watered"),
                    UNTextInputNotificationAction(identifier: "note", title: "Send", textInputButtonTitle: "Send", textInputPlaceholder: "A note"),
                ], intentIdentifiers: []),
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
        content.title = "The plant"
        content.body = "It wants water."
        content.interruptionLevel = .passive
        content.categoryIdentifier = "plant"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        Task {
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            await look()
        }
    }
}

@MainActor
private final class NotificationListener: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var presented = "nothing"
    @Published var answered = "nothing"

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        presented = notification.request.identifier
        return [.list]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let text = (response as? UNTextInputNotificationResponse)?.userText
        answered = response.actionIdentifier + (text.map { " '\($0)'" } ?? "")
    }
}

@_cdecl("tepui_demo_create_winui_notifications_session")
public func tepui_demo_create_winui_notifications_session() -> UInt64 {
    TepUIThread.withUIThread { TepWinUISessionRegistry.shared.createSession { TepNotificationsDemoView() } } ?? 0
}
#endif
