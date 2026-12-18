import SwiftUI

/// iOS grouped settings in the reference style: grey uppercase section labels,
/// each row its own card, title left, grey value + › right. Lives in its own tab.
/// Quick Launch, Accounts, Security, General and Budget are on the main page;
/// Recurring, Categories, iCloud backup and Data each open their own page.
/// Opened from the profile sheet (pushed as `SettingsList`); this wrapper
/// with its own stack is for debug screenshots.
struct SettingsView: View {
    var body: some View {
        NavigationStack { SettingsList() }
    }

    @ViewBuilder static func destination(_ route: SettingsRoute) -> some View {
        switch route {
        case .quickLaunch: QuickLaunchView()
        case .bankMessages: BankMessagesView()
        case .categoryBudgets: CategoryBudgetsView()
        case .importStatement: StatementImportView()
        case .recurring: SettingsPage(title: "Recurring") { RecurringSection() }
        case .categories: SettingsPage(title: "Categories") { CategoriesSection() }
        case .cloudBackup: SettingsPage(title: "iCloud Drive backup") { CloudBackupSection() }
        case .data: SettingsPage(title: "Data") { DataSettingsSection() }
        case .people: PeopleView()
        }
    }
}

/// The settings page itself; push it inside a NavigationStack.
struct SettingsList: View {
    @AppStorage(Appearance.key) private var appearance = Appearance.system.rawValue

    var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SettingsSection(title: "Appearance") {
                        Pills(options: Appearance.allCases.map { ($0.rawValue, $0.title) }, selection: $appearance)
                            .padding(.vertical, 6)
                    }
                    SettingsSection(title: "Quick Launch", hint: "Log expenses from Siri, the Action button, Back Tap or a widget without opening Expy.") {
                        SettingsLinkRow(title: "Quick Launch setup", subtitle: "Siri, Shortcuts, Action button, Back Tap, widgets", route: .quickLaunch)
                        SettingsLinkRow(title: "Bank SMS & email", subtitle: "Suggest entries from bank messages", route: .bankMessages)
                    }
                    AccountsSection()
                    SecuritySettingsSection()
                    GeneralSettingsSection()
                    BudgetSettingsSection()
                    SettingsSection(title: "More") {
                        PeopleLinkRow()
                        SettingsLinkRow(title: "Recurring", subtitle: "Rent, subscriptions, EMIs, salary", route: .recurring)
                        SettingsLinkRow(title: "Categories", subtitle: "Edit, reorder, convert to Others", route: .categories)
                        SettingsLinkRow(title: "iCloud Drive backup", subtitle: "Automatic backups to iCloud Drive", route: .cloudBackup)
                        SettingsLinkRow(title: "Data", subtitle: "Export to Excel or CSV, back up, restore, erase", route: .data)
                    }
                    Text("Expy \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "") · data stays on this iPhone")
                        .font(.tFootnote).foregroundStyle(Theme.faint)
                        .frame(maxWidth: .infinity).padding(.vertical, 36)
                }
                .padding(.horizontal, Theme.gutter)
            }
            .background(Theme.canvas)
            #if DEBUG
            .defaultScrollAnchor(UnitPoint(x: 0.5, y: Demo.value("-demoAnchor").flatMap(Double.init) ?? (Demo.value("-demoAnchor") == "mid" ? 0.3 : 0)))
            #endif
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: SettingsRoute.self) { SettingsView.destination($0) }
            .toolbar {
                ToolbarItem(placement: .principal) { Text("Settings").font(.tTitle) }
            }
            .toolbarBackground(Theme.canvas, for: .navigationBar)
    }
}
