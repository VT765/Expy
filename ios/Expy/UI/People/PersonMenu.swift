import SwiftData
import SwiftUI

/// "For others ⌃⌄" / "For Rahul ⌃⌄": picks who a share is for, or adds
/// someone new. Nil means others in general (no one in particular). With
/// `lending`, it reads "Lent to Rahul" and someone must be picked.
struct PersonMenu: View {
    @Binding var personId: String?
    var lending = false
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @State private var adding = false
    @State private var newName = ""

    var body: some View {
        Menu {
            Picker("Who", selection: $personId) {
                if !lending { Label("Others", systemImage: "person.2").tag(String?.none) }
                ForEach(people) { p in Text(p.name).tag(Optional(p.id)) }
            }
            Button("Add person…", systemImage: "person.badge.plus") {
                newName = ""
                adding = true
            }
        } label: {
            HStack(spacing: 4) {
                Text(title).lineLimit(1)
                Image(systemName: "chevron.up.chevron.down").font(.app(10, .semibold)).accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .accessibilityLabel(lending ? "Lent to" : "Spent for")
        .accessibilityValue(name ?? (lending ? "No one chosen" : "Others"))
        .accessibilityHint(lending ? "Choose who you lent the money to" : "Choose who this share is for")
        .alert("Add person", isPresented: $adding) {
            TextField("Name", text: $newName).textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Add", action: add)
        } message: {
            Text("Someone you pay for and who pays you back, like a roommate.")
        }
    }

    private var name: String? { people.first { $0.id == personId }?.name }
    private var title: String {
        if lending { return name.map { "Lent to \($0)" } ?? "Choose who" }
        return name.map { "For \($0)" } ?? "For others"
    }

    private func add() {
        let n = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        Haptics.selection()
        personId = DataStore.shared.addPerson(name: n).id
    }
}
