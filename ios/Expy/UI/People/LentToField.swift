import SwiftUI

/// Which way money moves between you and one person, from the entry's kind
/// and category: you lent it, you borrowed it, or you're paying a borrow back.
enum PersonRole: Equatable {
    case lent, borrowed, paidBack

    init?(kind: TransactionKind, categoryId: String?) {
        guard let categoryId, Defaults.isPersonMoney(kind: kind, categoryId: categoryId) else { return nil }
        self = categoryId == Defaults.lentCategoryId ? .lent : kind == .credit ? .borrowed : .paidBack
    }

    /// "Lent to Rahul", or "Choose who" before anyone is picked.
    func title(_ name: String?) -> String {
        guard let name else { return "Choose who" }
        switch self {
        case .lent: return "Lent to \(name)"
        case .borrowed: return "Borrowed from \(name)"
        case .paidBack: return "Paid back to \(name)"
        }
    }

    var label: String {
        switch self {
        case .lent: "Lent to"
        case .borrowed: "Borrowed from"
        case .paidBack: "Paid back to"
        }
    }

    var prompt: String {
        switch self {
        case .lent: "Pick who you lent it to."
        case .borrowed: "Pick who you borrowed it from."
        case .paidBack: "Pick who you paid back."
        }
    }

    var effect: String {
        switch self {
        case .lent: "Not counted as spending. Adds to what they owe you."
        case .borrowed: "Not counted as income. You owe it back."
        case .paidBack: "Not counted as spending. Lowers what you owe them."
        }
    }

    var icon: String {
        switch self {
        case .lent, .paidBack: "arrow.up.forward.circle"
        case .borrowed: "arrow.down.left.circle"
        }
    }
}

/// Shown instead of Me | Others for Lent money or Borrowed money: who the
/// money went to or came from (required), and what it does.
struct LentToField: View {
    @Binding var personId: String?
    var role = PersonRole.lent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: role.icon)
                    .font(.app(14, .semibold))
                    .foregroundStyle(Theme.sub)
                    .accessibilityHidden(true)
                PersonMenu(personId: $personId, role: role)
                    .font(.app(15, .semibold))
                    .tint(personId == nil ? Theme.highlight : Theme.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(personId == nil ? Theme.highlight : Theme.well, lineWidth: 1))
            Text(personId == nil ? role.prompt : role.effect)
                .font(.app(12))
                .foregroundStyle(Theme.sub)
                .padding(.leading, 4)
                .contentTransition(.opacity)
        }
        .animation(.snappy(duration: 0.2), value: personId)
    }
}
