import SwiftData
import SwiftUI

/// One person: what they owe (or you owe them), Settle up / Pay back, Lend,
/// Borrow, and every share, loan, borrow and repayment.
/// Rename or delete them from the ••• menu.
struct PersonDetailView: View {
    let personId: String
    @Query(filter: #Predicate<Entry> { $0.deletedAt == nil }) private var entries: [Entry]
    @Query private var people: [Person]
    @Query private var categories: [ExpenseCategory]
    @State private var sheet: SettleUpSheet.Mode?
    @State private var renaming = false
    @State private var newName = ""
    @State private var confirmingDelete = false
    /// An entry in the history waiting for its delete to be confirmed.
    @State private var deleting: Entry?
    @State private var confirmingEntryDelete = false
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Companies.key) private var companyRaw = ""

    private var person: Person? { people.first { $0.id == personId } }

    var body: some View {
        let owed = PeopleLedger.owed(by: personId, in: entries)
        let history = PeopleLedger.history(of: personId, in: entries)
        let names = Dictionary(categories.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })
        let name = person?.name ?? "Someone"
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 10) {
                    PersonAvatar(name: name, size: 56)
                    Text(owed > 0.004 ? "\(name) owes you" : owed < -0.004 ? "You owe \(name)" : "All square with \(name)")
                        .font(.tBodySemibold).foregroundStyle(Theme.sub)
                    if abs(owed) >= 0.005 {
                        Text(Fmt.money(abs(owed)))
                            .font(.app(38, .bold)).monospacedDigit()
                            .foregroundStyle(owed > 0 ? Theme.ink : Theme.danger)
                            .contentTransition(.numericText())
                    }
                    // Settling goes whichever way the balance does: they pay you
                    // back, or you pay them back.
                    PrimaryButton(title: owed < -0.004 ? "Pay back" : "Settle up", icon: "checkmark.circle") {
                        sheet = owed < -0.004 ? .payBack : .settle
                    }
                    .disabled(abs(owed) <= 0.004)
                    .accessibilityHint(owed < -0.004 ? "Record money you paid \(name) back" : "Record money \(name) paid you back")
                    .padding(.top, 6)
                    HStack(spacing: 10) {
                        PrimaryButton(title: "Lend", role: .secondary, icon: "arrow.up.forward") { sheet = .lend }
                            .accessibilityHint("Record money you gave \(name)")
                        PrimaryButton(title: "Borrow", role: .secondary, icon: "arrow.down.left") { sheet = .borrow }
                            .accessibilityHint("Record money \(name) gave you")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(18)
                .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
                .padding(.top, 16)
                .accessibilityElement(children: .contain)

                SettingsSection(title: "History",
                                hint: history.isEmpty ? "Shares you pay for \(name), money you lend or borrow, and repayments show up here." : nil) {
                    if !history.isEmpty {
                        VStack(spacing: 0) {
                            ForEach(history) { e in
                                PersonHistoryRow(entry: e, categoryName: names[e.categoryId])
                                    .contextMenu {
                                        Button("Delete", systemImage: "trash", role: .destructive) {
                                            deleting = e
                                            confirmingEntryDelete = true
                                        }
                                    }
                                if e.id != history.last?.id {
                                    Rectangle().fill(Theme.well).frame(height: 0.5).padding(.leading, 56)
                                }
                            }
                        }
                        .background(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous).fill(Theme.card))
                    }
                }
            }
            .padding(.horizontal, Theme.gutter)
            .padding(.bottom, 32)
            .animation(.snappy(duration: 0.25), value: history.map(\.id))
        }
        .background(Theme.canvas)
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Rename", systemImage: "pencil") {
                        newName = name
                        renaming = true
                    }
                    // A company (an employer that pays you back) shows under Companies in Analytics.
                    Button(Companies.ids(companyRaw).contains(personId) ? "Not a company" : "Mark as company",
                           systemImage: "building.2") {
                        Haptics.selection()
                        companyRaw = Companies.toggling(personId, in: companyRaw)
                    }
                    Button("Delete person", systemImage: "trash", role: .destructive) { confirmingDelete = true }
                }
                .tint(Theme.ink)
            }
        }
        .sheet(item: $sheet) { mode in
            if let person { SettleUpSheet(person: person, owed: owed, mode: mode) }
        }
        .alert("Rename", isPresented: $renaming) {
            TextField("Name", text: $newName).textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                let n = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if let person, !n.isEmpty { DataStore.shared.renamePerson(person, to: n) }
            }
        }
        .confirmationDialog("Delete \(Fmt.money(deleting?.amount ?? 0))?", isPresented: $confirmingEntryDelete,
                            titleVisibility: .visible, presenting: deleting) { e in
            Button("Delete Entry", role: .destructive) { delete(e) }
            Button("Cancel", role: .cancel) {}
        } message: { e in
            Text(e.note.isEmpty ? e.date.formatted(.dateTime.day().month(.abbreviated)) : e.note)
        }
        .confirmationDialog("Delete \(name)?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let person { DataStore.shared.deletePerson(person) }
                dismiss()
            }
        } message: {
            Text(owed > 0.004
                 ? "\(name) still owes you \(Fmt.money(owed)). Their shares stay as spent on others, and their repayments become ordinary credits."
                 : "Their shares stay as spent on others, and their repayments become ordinary credits.")
        }
    }

    private func delete(_ e: Entry) {
        DataStore.shared.deleteEntry(e)
        Haptics.soft()
        ToastCenter.shared.show("Entry deleted", action: ("Undo", { DataStore.shared.restoreEntry(e) }))
    }
}
