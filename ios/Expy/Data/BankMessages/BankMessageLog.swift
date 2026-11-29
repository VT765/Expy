import Foundation

/// What happened to the last bank message the automation sent, shown in
/// Settings → Bank SMS & email so a missing review is easy to explain.
enum BankMessageLog {
    private static let resultKey = "bankMessageLastResult"
    private static let dateKey = "bankMessageLastDate"

    static func record(_ result: String, now: Date = .now) {
        UserDefaults.standard.set(result, forKey: resultKey)
        UserDefaults.standard.set(now, forKey: dateKey)
    }

    static var last: (result: String, date: Date)? {
        guard let r = UserDefaults.standard.string(forKey: resultKey),
              let d = UserDefaults.standard.object(forKey: dateKey) as? Date else { return nil }
        return (r, d)
    }
}
