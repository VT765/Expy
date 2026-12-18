import Observation
import SwiftUI

/// Selected tab, shared so any screen can jump to another (e.g. Settings).
/// `direction` tells the incoming page which side to slide in from.
@MainActor
@Observable
final class AppRouter {
    var tab = AppTab.tap {
        didSet { direction = tab.rawValue >= oldValue.rawValue ? 1 : -1 }
    }
    /// 1 = moved right in tab order (slide in from the trailing edge), -1 = left.
    private(set) var direction = 1

    init() {
        #if DEBUG
        if let raw = Demo.value("-startTab").flatMap(Int.init), let t = AppTab(rawValue: raw) { tab = t }
        #endif
    }

    /// Set by Analytics, picked up (and cleared) by History.
    var historyRequest: HistoryRequest?
    /// Pages pushed inside the Profile tab (Settings and its pages).
    var profilePath = NavigationPath()

    /// Opens Settings inside the Profile tab.
    func showSettings() {
        profilePath = NavigationPath([ProfileRoute.settings])
        tab = .profile
    }

    /// Switches to History filtered to one category and period.
    func showHistory(_ request: HistoryRequest) {
        historyRequest = request
        showHistory()
    }

    func showHistory() { tab = .history }

    /// The notification list, opened from the bell on Home.
    var showingNotifications = false

    /// Home, with the notification list open (from a bank-message notification).
    func showNotifications() {
        tab = .tap
        showingNotifications = true
    }

    /// The neighbouring tab in swipe order, if any.
    func neighbour(of tab: AppTab, by step: Int) -> AppTab? { AppTab(rawValue: tab.rawValue + step) }
}

extension Notification.Name {
    /// Switches tab; the object is the `AppTab` (sent for widget links).
    static let showTab = Notification.Name("expy.showTab")
    /// Opens Settings (inside the Profile tab); sent for expy://settings.
    static let openSettings = Notification.Name("expy.openSettings")
}

extension EnvironmentValues {
    @Entry var appRouter: AppRouter?
}
