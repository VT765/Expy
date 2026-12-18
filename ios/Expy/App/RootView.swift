import SwiftUI

/// Tabs (History · Home · Insights · Profile) in the system tab bar, each
/// swipeable to its neighbours, behind the lock screen, plus the toast
/// overlay, haptics player and app-switcher privacy cover.
struct RootView: View {
    @State private var lock = LockManager.shared
    @State private var haptics = HapticFeedback.shared
    @State private var router = AppRouter()
    @State private var entryCards = EntryCardPresenter()
    /// Cold launch only; UI tests and debug screenshots pass -noSplash.
    @State private var showSplash = !ProcessInfo.processInfo.arguments.contains("-noSplash") && DebugScreen.requested == nil
    @Environment(\.scenePhase) private var phase
    @AppStorage(Appearance.key) private var appearance = Appearance.system.rawValue

    var body: some View {
        ZStack {
            if let solo = DebugScreen.requested {
                DebugScreen(screen: solo)
            } else if !lock.isLocked {
                TabView(selection: $router.tab) {
                    HistoryView().pageSwipe(.history)
                        .tabItem { Label(AppTab.history.title, systemImage: AppTab.history.icon) }.tag(AppTab.history)
                    TapView().pageSwipe(.tap)
                        .tabItem { Label(AppTab.tap.title, systemImage: AppTab.tap.icon) }.tag(AppTab.tap)
                    AnalyticsView().pageSwipe(.insights)
                        .tabItem { Label(AppTab.insights.title, systemImage: AppTab.insights.icon) }.tag(AppTab.insights)
                    ProfileView(router: router).pageSwipe(.profile)
                        .tabItem { Label(AppTab.profile.title, systemImage: AppTab.profile.icon) }.tag(AppTab.profile)
                }
                .environment(\.appRouter, router)
                .environment(\.entryCards, entryCards)
                .onChange(of: router.tab) { Haptics.selection() }
                .onReceive(NotificationCenter.default.publisher(for: .openReviewInbox)) { _ in router.showNotifications() }
                .sheet(isPresented: $router.showingNotifications) { NotificationsView() }
            }
            // Entry cards float over everything, tab bar included, on a blurred backdrop.
            if !lock.isLocked { EntryCardOverlay(presenter: entryCards) }
            if lock.isLocked { LockView().transition(.opacity) }
            // Privacy cover for the app switcher snapshot.
            Theme.canvas.ignoresSafeArea()
                .opacity(phase != .active && lock.enabled ? 1 : 0)
                .allowsHitTesting(false)
            ToastOverlay()
            if showSplash {
                SplashView(finish: hideSplash).zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.2), value: lock.isLocked)
        .sensoryFeedback(trigger: haptics.tick) { _, _ in haptics.pending }
        // The "Log expense" control (Control Center, Lock Screen, Action button).
        .onReceive(NotificationCenter.default.publisher(for: LogExpenseRequest.notification)) { _ in openTapForControl() }
        .onAppear(perform: openTapForControl)
        // Widget links (expy://add, expy://settings); kept here so they still land while locked.
        .onReceive(NotificationCenter.default.publisher(for: .showTab)) { n in
            if let tab = n.object as? AppTab { router.tab = tab }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openSettings)) { _ in router.showSettings() }
        .preferredColorScheme(Appearance(rawValue: appearance)?.scheme)
        #if DEBUG
        .onAppear(perform: openDemoCard)
        #endif
    }

    private func hideSplash() { showSplash = false }

    /// Lands on Tap when the "Log expense" control opened the app.
    private func openTapForControl() {
        guard LogExpenseRequest.pending else { return }
        LogExpenseRequest.pending = false
        router.tab = .tap
    }

    #if DEBUG
    /// `-demoCard detail|edit` opens a card on the latest entry for screenshots.
    private func openDemoCard() {
        guard let which = Demo.value("-demoCard"),
              let e = DataStore.shared.fetch(Entry.self, #Predicate { $0.deletedAt == nil }).max(by: { $0.createdAt < $1.createdAt })
        else { return }
        if which == "edit" { entryCards.edit(e) } else { entryCards.show(e) }
    }
    #endif
}
