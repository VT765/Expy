import SwiftData
import SwiftUI

/// Records someone paying you back: how much (all they owe to start with),
/// into which account, and when. Saved as a repayment, not income.
struct SettleUpSheet: View {
    let person: Person
    let owed: Double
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
        if Money.paise(amount) > Money.paise(owed) { return "\(person.name) owes \(Fmt.money(owed)) at most" }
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
                                .accessibilityLabel("Amount paid back, in rupees")
                        }
                        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(error != nil ? Theme.danger : .clear, lineWidth: 1))
                        Text(error ?? caption)
                            .font(.app(12, error != nil ? .semibold : .regular))
                            .foregroundStyle(error != nil ? Theme.danger : Theme.sub)
                            .padding(.leading, 4)
                    }
                    AccountMenuField(title: "Received in", selection: $accountId, accounts: accounts, allowsNone: true)
                    DatePicker("Date", selection: $date, displayedComponents: .date).tint(Theme.highlight).font(.tBody)
                    TitledGroup(title: "Note") {
                        TextField("UPI, cash…", text: $note).fieldStyle()
                    }
                    Text("A repayment lowers what \(person.name) owes and adds to the account. It isn't counted as income.")
                        .font(.tFootnote).foregroundStyle(Theme.sub)
                }
                .padding(Theme.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: amount > 0 ? "Record \(Fmt.money(amount)) from \(person.name)" : "Record repayment", action: save)
                    .disabled(amount <= 0 || error != nil)
                    .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle("Settle up with \(person.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.tint(Theme.sub) } }
        }
        .presentationDetents([.large])
        .presentationBackground(Theme.card)
        .onAppear {
            amountText = AmountInput.trimmed(owed)
            accountId = accounts.first?.id
        }
        .onChange(of: amountText) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { amountText = clean }
        }
    }

    private var caption: String {
        guard amount > 0, amount < owed - 0.004 else { return "Everything \(person.name) owes" }
        return "\(Fmt.money(owed - amount)) still owed after this"
    }

    private func save() {
        guard amount > 0, error == nil else { return }
        let e = DataStore.shared.settleUp(person, amount: amount, accountId: accountId,
                                          date: AmountInput.withCurrentTime(date, now: .now), note: note)
        Haptics.success()
        ToastCenter.shared.show("\(person.name) paid back \(Fmt.money(amount))",
                                action: ("Undo", { DataStore.shared.deleteEntry(e) }))
        dismiss()
    }
}
