import SwiftData
import SwiftUI

/// A short overview of you: name, how long you've logged, money across
/// accounts, this month's spending, what you're owed and owe (people and
/// people), counts, a quick theme switch, and Settings.
struct ProfileView: View {
    static let nameKey = "profileName"
    @AppStorage(nameKey) private var name = ""
    @AppStorage(Appearance.key) private var appearance = Appearance.system.rawValue
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }) private var entries: [Entry]
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }) private var accounts: [Account]
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]
    @Bindable var router: AppRouter
    @State private var editingName = false
    @State private var draftName = ""

    var body: some View {
        NavigationStack(path: $router.profilePath) {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    moneyCard.padding(.top, 20)
                    counts.padding(.top, 10)
                    VStack(alignment: .leading, spacing: 8) {
                        SectionLabel(text: "Theme")
                        Pills(options: Appearance.allCases.map { ($0.rawValue, $0.title) }, selection: $appearance)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 24)
                    links.padding(.top, 24)
                }
                .padding(.horizontal, Theme.gutter)
                .padding(.bottom, 32)
            }
            .background(Theme.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { _ in SettingsList() }
            .navigationDestination(for: SettingsRoute.self) { SettingsView.destination($0) }
            .alert("Your name", isPresented: $editingName) {
                TextField("Name", text: $draftName)
                Button("Save") { name = draftName.trimmingCharacters(in: .whitespaces) }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            ProfileAvatar(name: name, size: 76)
            Button { editName() } label: {
                HStack(spacing: 6) {
                    Text(name.isEmpty ? "Add your name" : name).font(.app(22, .bold)).foregroundStyle(Theme.ink)
                    Image(systemName: "pencil").font(.app(14, .semibold)).foregroundStyle(Theme.faint)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(name.isEmpty ? "Add your name" : "Name \(name), edit")
            if let since {
                Text("Logging since \(since) · \(entries.count) entries").font(.app(13)).foregroundStyle(Theme.sub)
            }
        }
        .padding(.top, 24)
    }

    private var since: String? {
        entries.map(\.date).min()?.formatted(.dateTime.month(.abbreviated).year())
    }

    private var moneyCard: some View {
        let total = accounts.reduce(0.0) { $0 + DataStore.balance(of: $1, entries: entries) }
        let monthStart = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
        let spent = Money.rupees(entries.filter { $0.isMySpending && $0.date >= monthStart }.reduce(0) { $0 + $1.amountPaise })
        let owed = Money.paise(PeopleLedger.totalOwed(entries, people: people))
        let owe = Money.paise(PeopleLedger.totalYouOwe(entries, people: people))
        return VStack(spacing: 14) {
            HStack(alignment: .top) {
                stat("All accounts", Fmt.money(total), alignment: .leading)
                Spacer()
                stat("Spent this month", Fmt.money(spent), alignment: .trailing)
            }
            OwedOweTiles(owedToYou: owed, youOwe: owe)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
    }

    private func stat(_ title: String, _ value: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(title).font(.app(12.5)).foregroundStyle(Theme.sub)
            Text(value).font(.app(24, .bold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .combine)
    }

    private var counts: some View {
        HStack(spacing: 8) {
            count(accounts.count, "Accounts")
            count(people.count, "People")
            count(entries.count, "Entries")
        }
    }

    private func count(_ n: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(n)").font(.app(19, .bold)).monospacedDigit()
            Text(label).font(.app(11.5)).foregroundStyle(Theme.sub)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.card))
        .accessibilityElement(children: .combine)
    }

    private var links: some View {
        VStack(spacing: 0) {
            NavigationLink(value: ProfileRoute.settings) { linkRow("gearshape", "Settings") }
            Divider().overlay(Theme.well).padding(.leading, 46)
            NavigationLink(value: SettingsRoute.cloudBackup) { linkRow("icloud", "Backup") }
            Divider().overlay(Theme.well).padding(.leading, 46)
            NavigationLink(value: SettingsRoute.people) { linkRow("person.2", "People & loans") }
        }
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
    }

    private func linkRow(_ icon: String, _ title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.app(15)).foregroundStyle(Theme.sub)
                .frame(width: 32, height: 32).background(RoundedRectangle(cornerRadius: 9).fill(Theme.raised))
            Text(title).font(.app(15.5)).foregroundStyle(Theme.ink)
            Spacer()
            Image(systemName: "chevron.right").font(.app(13, .semibold)).foregroundStyle(Theme.faint)
        }
        .frame(minHeight: 52).contentShape(.rect)
    }

    private func editName() {
        draftName = name
        editingName = true
    }
}
