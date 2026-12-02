import SwiftData
import SwiftUI

/// Everyone you split with and what each owes you. Tap a person for their
/// shares, repayments and Settle up. Shown from Settings and from the
/// "Spent on others" card in Analytics.
struct PeopleView: View {
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }) private var entries: [Entry]
    @State private var adding = false
    @State private var newName = ""

    var body: some View {
        let owed = PeopleLedger.owedPaise(entries)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                let youOwe = PeopleLedger.totalYouOwe(entries, people: people)
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Owed to you").font(.tFootnote).foregroundStyle(Theme.sub)
                        Text(Fmt.money(PeopleLedger.totalOwed(entries, people: people)))
                            .font(.app(34, .bold)).monospacedDigit().contentTransition(.numericText())
                            .lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    // Only when you've borrowed: what you owe others.
                    if youOwe > 0.004 {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("You owe").font(.tFootnote).foregroundStyle(Theme.sub)
                            Text(Fmt.money(youOwe))
                                .font(.app(34, .bold)).monospacedDigit().foregroundStyle(Theme.danger)
                                .contentTransition(.numericText())
                                .lineLimit(1).minimumScaleFactor(0.6)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
                .accessibilityElement(children: .contain)
                .padding(.top, 16)

                SettingsSection(title: "People", hint: "When you log a shared expense, pick Others, then the person and their share.") {
                    VStack(spacing: 0) {
                        ForEach(people) { p in
                            NavigationLink(value: PersonRoute(personId: p.id)) {
                                row(p, owed: Money.rupees(owed[p.id] ?? 0))
                            }
                            .buttonStyle(RowPressStyle())
                            Rectangle().fill(Theme.well).frame(height: 0.5).padding(.leading, 66)
                        }
                        Button {
                            newName = ""
                            adding = true
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "person.badge.plus").font(.app(17, .semibold)).frame(width: 36)
                                Text("Add person").font(.app(16, .semibold))
                                Spacer()
                            }
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, 16).frame(height: 56)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
                }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.bottom, 32)
        }
        .background(Theme.canvas)
        .navigationTitle("People")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: PersonRoute.self) { PersonDetailView(personId: $0.personId) }
        .alert("Add person", isPresented: $adding) {
            TextField("Name", text: $newName).textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Add") {
                let n = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !n.isEmpty { DataStore.shared.addPerson(name: n) }
            }
        } message: {
            Text("Someone you pay for and who pays you back, like a roommate.")
        }
    }

    private func row(_ p: Person, owed: Double) -> some View {
        HStack(spacing: 14) {
            PersonAvatar(name: p.name)
            VStack(alignment: .leading, spacing: 2) {
                Text(p.name).font(.app(16, .semibold)).lineLimit(1)
                Text(owed > 0.004 ? "owes you" : owed < -0.004 ? "you owe" : "all square")
                    .font(.tFootnote).foregroundStyle(Theme.sub)
            }
            Spacer()
            OwedAmount(owed: owed)
            Image(systemName: "chevron.right").font(.app(13, .semibold)).foregroundStyle(Theme.faint).accessibilityHidden(true)
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 16).frame(height: 64)
        .contentShape(.rect)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PeopleLedger.summary(name: p.name, owed: owed))
    }
}
