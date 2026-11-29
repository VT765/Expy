import SwiftData
import SwiftUI
import UserNotifications

@main
struct ExpyApp: App {
    @Environment(\.scenePhase) private var phase

    init() {
        _ = DataStore.shared // seeds defaults
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-seedDemo") { DataStore.shared.seedDemo() }
        if ProcessInfo.processInfo.arguments.contains("-demoInbox") { DataStore.shared.seedDemoInbox() }
        #endif
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // Follows the system appearance: light (blue, black, white) or dark.
                .tint(Theme.highlight)
                .onOpenURL(perform: open)
                // Past midnight with the app open: today and the week move on for the widgets.
                .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in WidgetSync.shared.refresh() }
        }
        .modelContainer(Persistence.container)
        .onChange(of: phase) { _, newPhase in phaseChanged(newPhase) }
    }

    /// expy://add?amount=80&cat=Food&type=expense&note=Chai opens Tap (prefilled
    /// when it has values); expy://settings opens Settings. Widgets use both.
    private func open(_ url: URL) {
        if url.host() == "settings" {
            NotificationCenter.default.post(name: .showTab, object: AppTab.settings)
            return
        }
        if url.host() == "add" { NotificationCenter.default.post(name: .showTab, object: AppTab.tap) }
        guard let p = Prefill(url: url) else { return }
        Prefill.pending = p
        NotificationCenter.default.post(name: .prefillEntry, object: p)
    }

    private func phaseChanged(_ newPhase: ScenePhase) {
        switch newPhase {
        case .background:
            LockManager.shared.didEnterBackground()
            DataStore.shared.save()
            if CloudBackup.shared.isEnabled { CloudBackup.shared.backupNow() }
        case .active:
            LockManager.shared.willEnterForeground()
            RecurringEngine.processDue()
            CloudBackup.shared.backupIfStale()
            // Covers a day change while Expy was closed.
            WidgetSync.shared.refresh()
        default:
            break
        }
    }
}
