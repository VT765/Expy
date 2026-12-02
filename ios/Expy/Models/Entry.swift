import Foundation
import SwiftData

typealias Entry = SchemaV6.Entry

extension SchemaV6 {
    /// One expense, credit or transfer. Transfers move money from
    /// `accountId` to `toAccountId` and have no category.
    @Model
    final class Entry {
        @Attribute(.unique) var id: String
        @Attribute(originalName: "type") var kindRaw: String
        var amountPaise: Int
        var categoryId: String
        var note: String
        var date: Date
        var createdAt: Date
        var updatedAt: Date
        var deletedAt: Date?
        /// Account the money moved through (the source for transfers); nil = unassigned.
        var accountId: String?
        /// Destination account; transfers only.
        var toAccountId: String?
        /// The recurring rule that created this entry, if any.
        var recurringRuleId: String?
        /// Spent on someone else (who goes in the note). Kept out of "My spending".
        var forOthers: Bool = false
        /// Who a share is for (expenses for others) or who paid you back
        /// (settlements). Nil = not assigned to anyone.
        var personId: String?
        /// Shared by the two halves of a split (my part and theirs).
        var splitId: String?
        /// Money between you and a person rather than spending or income. On
        /// a credit: they paid you back (lowers what they owe). On an expense:
        /// you lent them money (raises what they owe). Either way it moves the
        /// account balance but never counts as spending or income.
        var settlement: Bool = false

        init(id: String = "tx_\(UUID().uuidString.lowercased())", kind: TransactionKind, amountPaise: Int, categoryId: String,
             note: String = "", date: Date, accountId: String? = nil, toAccountId: String? = nil, recurringRuleId: String? = nil,
             forOthers: Bool = false, personId: String? = nil, splitId: String? = nil, settlement: Bool = false, createdAt: Date = .now, updatedAt: Date = .now, deletedAt: Date? = nil) {
            self.id = id
            self.forOthers = forOthers
            self.personId = personId
            self.splitId = splitId
            self.settlement = settlement
            self.kindRaw = kind.rawValue
            self.amountPaise = amountPaise
            self.categoryId = categoryId
            self.note = note
            self.date = date
            self.accountId = accountId
            self.toAccountId = toAccountId
            self.recurringRuleId = recurringRuleId
            self.createdAt = createdAt
            self.updatedAt = updatedAt
            self.deletedAt = deletedAt
        }

        var kind: TransactionKind {
            get { TransactionKind(rawValue: kindRaw) ?? .expense }
            set { kindRaw = newValue.rawValue }
        }

        var isCredit: Bool { kind == .credit }
        /// Money someone paid you back (see `settlement`).
        var isSettlement: Bool { kind == .credit && settlement && categoryId != Defaults.borrowedCategoryId }
        /// Money you lent someone (see `settlement`).
        var isLent: Bool { kind == .expense && settlement && categoryId != Defaults.borrowedCategoryId }
        /// Money someone lent you: you owe it back. Not income.
        var isBorrowed: Bool { kind == .credit && settlement && categoryId == Defaults.borrowedCategoryId }
        /// You paying back money you borrowed. Not spending.
        var isPayingBack: Bool { kind == .expense && settlement && categoryId == Defaults.borrowedCategoryId }
        /// A credit that counts as money received (not a repayment).
        var isIncome: Bool { kind == .credit && !settlement }
        var isTransfer: Bool { kind == .transfer }
        /// An expense that counts as my spending.
        var isMySpending: Bool { kind == .expense && !forOthers && !settlement }
        /// An expense spent on someone else.
        var isForOthers: Bool { kind == .expense && forOthers && !settlement }

        /// Rupees.
        var amount: Double {
            get { Money.rupees(amountPaise) }
            set { amountPaise = Money.paise(newValue) }
        }

        /// Effect on my spending in paise: my expenses add, credits subtract;
        /// transfers, money spent on others, loans and repayments don't count.
        var spendPaise: Int {
            switch kind {
            case .expense: forOthers || settlement ? 0 : amountPaise
            case .credit: settlement ? 0 : -amountPaise
            case .transfer: 0
            }
        }

        /// Effect on spending in rupees (see `spendPaise`).
        var signedAmount: Double { Money.rupees(spendPaise) }

        /// Change this entry makes to an account's balance, in paise.
        func balanceEffect(on accountId: String) -> Int {
            var delta = 0
            if self.accountId == accountId { delta += kind == .credit ? amountPaise : -amountPaise }
            if kind == .transfer, toAccountId == accountId { delta += amountPaise }
            return delta
        }
    }
}
