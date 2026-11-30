import SwiftData
import SwiftUI

/// Records money moving between you and a person: them paying you back
/// (starts at all they owe; saved as a repayment, not income) or you
/// lending to them (saved in "Lent money", not spending). Either way: how
/// much, which account, when.
struct SettleUpSheet: View {
    enum Mode { case settle, lend }

    let person: Person
    let owed: Double
    var mode = Mode.settle
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }, sort: \Account.order) private var accounts: [Account]
    @State private var amountText = ""
    @State private var accountId: String?
    @State private var date = Date.now
    @State private var note = ""
    @FocusState private var amountFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private var amount: Double { AmountInput.value(amountText) }
    private var error: String? {
        guard !amountText.isEmpty else { return nil }
        if amount <= 0 { return "Enter an amount above ₹0" }
        if mode == .settle, Money.paise(amount) > Money.paise(owed) { return "\(person.name) owes \(Fmt.money(owed)) at most" }
        return nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text("₹").font(.app(22, .bold)).foregroundStyle(Theme.sub).padding(.leading, 16)
                                .accessibilityHidden(true)
                            TextField("Amount", text: $amountText)
                                .keyboardType(.decimalPad)
                                .focused($amountFocused)
                                .font(.app(22, .bold)).monospacedDigit()
                                .padding(.trailing, 16).frame(minHeight: 48)
                                .accessibilityLabel(mode == .lend ? "Amount lent, in rupees" : "Amount paid back, in rupees")
                        }
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(error != nil ? Theme.danger : .clear, lineWidth: 1))
                        Text(error ?? caption)
                            .font(.app(12, error != nil ? .semibold : .regular))
                            .foregroundStyle(error != nil ? Theme.danger : Theme.sub)
                            .padding(.leading, 4)
                    }
                    AccountMenuField(title: mode == .lend ? "Paid from" : "Received in", selection: $accountId, accounts: accounts,
                                     allowsNone: true)
                    DatePicker("Date", selection: $date, displayedComponents: .date).tint(Theme.highlight).font(.tBody)
                    TitledGroup(title: "Note") {
                        TextField("UPI, cash…", text: $note).fieldStyle()
                    }
                    Text(mode == .lend
                         ? "Lending adds to what \(person.name) owes and comes out of the account. It isn't counted as spending."
                         : "A repayment lowers what \(person.name) owes and adds to the account. It isn't counted as income.")
                        .font(.tFootnote).foregroundStyle(Theme.sub)
                }
                .padding(Theme.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: buttonTitle, action: save)
                    .disabled(amount <= 0 || error != nil)
                    .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle(mode == .lend ? "Lend to \(person.name)" : "Settle up with \(person.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.tint(Theme.sub) } }
        }
        .presentationDetents([.large])
        .presentationBackground(Theme.card)
        .onAppear {
            amountText = mode == .settle ? AmountInput.trimmed(owed) : ""
            accountId = accounts.first?.id
            if mode == .lend { amountFocused = true }
        }
        .onChange(of: amountText) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { amountText = clean }
        }
    }

    private var buttonTitle: String {
        guard amount > 0 else { return mode == .lend ? "Record loan" : "Record repayment" }
        return mode == .lend ? "Lend \(Fmt.money(amount)) to \(person.name)" : "Record \(Fmt.money(amount)) from \(person.name)"
    }

    private var caption: String {
        if mode == .lend {
            return amount > 0 ? "\(person.name) will owe you \(Fmt.money(max(0, owed) + amount))" : "How much you gave \(person.name)"
        }
        guard amount > 0, amount < owed - 0.004 else { return "Everything \(person.name) owes" }
        return "\(Fmt.money(owed - amount)) still owed after this"
    }

    private func save() {
        guard amount > 0, error == nil else { return }
        let when = AmountInput.withCurrentTime(date, now: .now)
        let e = mode == .lend
            ? DataStore.shared.addEntry(kind: .expense, amount: amount, categoryId: Defaults.lentCategoryId, note: note, date: when,
                                        accountId: accountId, personId: person.id)
            : DataStore.shared.settleUp(person, amount: amount, accountId: accountId, date: when, note: note)
        Haptics.success()
        ToastCenter.shared.show(mode == .lend ? "Lent \(Fmt.money(amount)) to \(person.name)" : "\(person.name) paid back \(Fmt.money(amount))",
                                action: ("Undo", { DataStore.shared.deleteEntry(e) }))
        dismiss()
    }
}

extension SettleUpSheet.Mode: Identifiable {
    var id: Self { self }
}
