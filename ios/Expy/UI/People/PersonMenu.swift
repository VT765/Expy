import SwiftData
import SwiftUI

/// "For others ⌃⌄" / "For Rahul ⌃⌄": picks who a share is for, or adds
/// someone new. Nil means others in general (no one in particular). With a
/// `role` (lent, borrowed, paid back), it reads "Lent to Rahul" and someone
/// must be picked. `excluded` hides people already used elsewhere.
struct PersonMenu: View {
    @Binding var personId: String?
    var role: PersonRole?
    var excluded: Set<String> = []
    /// A share that must belong to someone: no "Others" choice.
    var required = false
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }, sort: \Person.order) private var people: [Person]
    @State private var adding = false
    @State private var newName = ""

    var body: some View {
        Menu {
            Picker("Who", selection: $personId) {
                if role == nil && !required { Label("Others", systemImage: "person.2").tag(String?.none) }
                ForEach(people.filter { $0.id == personId || !excluded.contains($0.id) }) { p in Text(p.name).tag(Optional(p.id)) }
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
        .accessibilityLabel(role?.label ?? "Spent for")
        .accessibilityValue(name ?? (role != nil ? "No one chosen" : "Others"))
        .accessibilityHint(role?.prompt ?? "Choose who this share is for")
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
        if let role { return role.title(name) }
        if required { return name ?? "Choose who" }
        return name.map { "For \($0)" } ?? "For others"
    }

    private func add() {
        let n = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        Haptics.selection()
        personId = DataStore.shared.addPerson(name: n).id
    }
}
