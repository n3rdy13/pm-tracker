import Foundation

/// The App Group the app and the widget extension both use.
/// Other apps (Work Time) share this group, so every key and file name starts with "pm.".
enum SharedGroup {
    static let id = "group.junweifu.top"
    static let snapshotKey = "pm.nextStop"

    /// False when the signed app or extension didn't get the App Group entitlement.
    /// UserDefaults(suiteName:) gives no error in that case, so check the container instead.
    static var isAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id) != nil
    }

    static var defaults: UserDefaults? {
        isAvailable ? UserDefaults(suiteName: id) : nil
    }

    static var snapshot: WidgetSnapshot? {
        get {
            defaults?.data(forKey: snapshotKey).flatMap { try? JSONDecoder().decode(WidgetSnapshot.self, from: $0) }
        }
        set {
            guard let newValue, let raw = try? JSONEncoder().encode(newValue) else { return }
            defaults?.set(raw, forKey: snapshotKey)
        }
    }
}
