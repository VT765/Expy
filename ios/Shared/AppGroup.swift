import Foundation

/// The App Group shared by Expy and its widgets. Only the small widget
/// snapshot lives here; the SwiftData store stays in the app's own container.
enum AppGroup {
    static let id = "group.com.varunthacker.expy"

    /// The shared container, or nil if the App Group entitlement is missing.
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id)
    }
}
