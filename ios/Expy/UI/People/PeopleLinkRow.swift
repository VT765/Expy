import SwiftData
import SwiftUI

/// Settings row for People, showing what's owed to you in total.
struct PeopleLinkRow: View {
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil && $0.personId != nil }) private var entries: [Entry]

    var body: some View {
        let owed = PeopleLedger.totalOwed(entries, people: people)
        SettingsLinkRow(title: "People", subtitle: "Split expenses, track who owes you, settle up",
                        value: owed > 0 ? Fmt.money(owed) : nil, route: .people)
    }
}
