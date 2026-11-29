import SwiftData
import SwiftUI

/// Compact "For others ₹ ___" row shown once Others is picked: how much of
/// `total` was spent on others. Empty means all of it; a smaller amount
/// splits the entry into my part and theirs. Must be above ₹0 and no more
/// than the total; the reason shows in red underneath. With a `personId`
/// binding, "For others" becomes a menu of people to split with. Half fills
/// in an even split. Used by Tap and by bank-message review.
struct OthersShareField: View {
    let total: Double
    @Binding var text: String
    var focused: FocusState<Bool>.Binding
    var personId: Binding<String?>?
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]

    private var value: Double { AmountInput.value(text) }
    private var error: String? { OthersSplit.error(total: total, others: text.isEmpty ? nil : value) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: "person.2")
                    .font(.app(13, .semibold))
                    .foregroundStyle(Theme.sub)
                    .accessibilityHidden(true)
                Group {
                    if let personId {
                        PersonMenu(personId: personId).tint(Theme.ink)
                    } else {
                        Text("For others")
                    }
                }
                .font(.app(13, .medium)).foregroundStyle(Theme.sub)
                Spacer(minLength: 8)
                Button("Half", action: half)
                    .font(.app(12, .semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 9).frame(minHeight: 26)
                    .background(Capsule().fill(Theme.raised))
                    .buttonStyle(.plain)
                    .disabled(total <= 0)
                    .accessibilityLabel("Split in half")
                Text("₹").font(.app(15, .semibold)).foregroundStyle(text.isEmpty ? Theme.faint : Theme.sub)
                    .accessibilityHidden(true)
                TextField("Amount for others", text: $text,
                          prompt: Text(total > 0 ? AmountInput.display(AmountInput.trimmed(total)) : "0")
                            .foregroundStyle(Theme.faint))
                    .keyboardType(.decimalPad)
                    .focused(focused)
                    .font(.app(15, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.trailing)
                    // Hug the digits so the ₹ sits right beside them.
                    .fixedSize()
                    .frame(minWidth: 24, alignment: .trailing)
                    .accessibilityLabel("Amount spent on others, in rupees")
                    .accessibilityHint("Leave empty if it was all for others")
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(error != nil ? Theme.danger : focused.wrappedValue ? Theme.sub : Theme.well, lineWidth: 1))
            .contentShape(.rect)
            .onTapGesture { focused.wrappedValue = true }
            Text(caption)
                .font(.app(12, error != nil ? .semibold : .regular))
                .foregroundStyle(error != nil ? Theme.danger : Theme.sub)
                .padding(.leading, 4)
                .contentTransition(.opacity)
                .accessibilityLabel(error.map { "Error: \($0)" } ?? caption)
        }
        .animation(.snappy(duration: 0.2), value: error)
        // Same input rules as the amount (digits, one point, two decimals).
        .onChange(of: text) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { text = clean }
        }
    }

    /// Who the share is for, by name once a person is picked.
    private var whom: String {
        personId.flatMap { id in people.first { $0.id == id.wrappedValue }?.name } ?? "Others"
    }

    /// Their half, rounded down to the paisa (you keep the odd paisa).
    private func half() {
        Haptics.selection()
        text = AmountInput.trimmed(Money.rupees(Money.paise(total) / 2))
    }

    /// The error, or what will be saved.
    private var caption: String {
        if let error { return error }
        guard !text.isEmpty, total > 0, value < total else {
            return whom == "Others" ? "All of it is for others. Type less to split it." : "All of it is for \(whom). Type less to split it."
        }
        let parts = OthersSplit.split(total: total, others: value)
        return "Me \(Fmt.money(parts.mine)) · \(whom) \(Fmt.money(parts.others))"
    }
}
