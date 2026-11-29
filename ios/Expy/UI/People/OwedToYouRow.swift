import SwiftData
import SwiftUI

/// "Owed to you ₹640 ›" under Spent on others in Analytics; opens People.
/// Hidden until you've added someone to split with.
struct OwedToYouRow: View {
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil && $0.personId != nil }) private var entries: [Entry]
    @State private var showing = false

    var body: some View {
        if !people.isEmpty {
            let owed = PeopleLedger.totalOwed(entries, people: people)
            Button { showing = true } label: {
                HStack(spacing: 10) {
                    Image(systemName: "person.2").font(.app(14, .semibold)).foregroundStyle(Theme.sub).accessibilityHidden(true)
                    Text("Owed to you").font(.tBody).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(Fmt.money(owed)).font(.app(16, .semibold)).monospacedDigit()
                        .foregroundStyle(owed > 0 ? Theme.positive : Theme.sub)
                    Image(systemName: "chevron.right").font(.app(13, .semibold)).foregroundStyle(Theme.faint).accessibilityHidden(true)
                }
                .padding(.horizontal, 12).frame(minHeight: 44)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.raised))
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Owed to you, \(Fmt.money(owed))")
            .accessibilityHint("Opens People")
            .sheet(isPresented: $showing) {
                NavigationStack {
                    PeopleView()
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showing = false }.tint(Theme.ink) } }
                }
                .presentationBackground(Theme.canvas)
            }
        }
    }
}
