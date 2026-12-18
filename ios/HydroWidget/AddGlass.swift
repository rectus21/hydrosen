import AppIntents
import Foundation

enum WidgetStore {
    static let group = "group.com.rectus.hydrosen"
    static var snapshot: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent("widget.plist")
    }
    static let pending = Notification.Name("HydroWidgetPending")
}

@available(iOS 17.0, *)
struct AddGlass: AppIntent {
    static var title: LocalizedStringResource = "HydroSen +1"
    static var openAppWhenRun: Bool { true }
    static var isDiscoverable: Bool { false }

    @MainActor
    func perform() async throws -> some IntentResult {
        UserDefaults(suiteName: WidgetStore.group)?.set(Date(), forKey: "widgetTap")
        NotificationCenter.default.post(name: WidgetStore.pending, object: nil)
        return .result()
    }
}
