import Foundation

/// An entry suggested by a bank message, waiting in the review list.
struct Suggestion: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: TransactionKind
    var amount: Double
    var date: Date
    var accountId: String?
    var categoryId: String
    var note: String
    var last4: String?
    var bank: String?
    var reference: String?
    /// An entry with the same day, amount and kind already exists.
    var possibleDuplicate = false
    /// Spent (partly) on others. Optional so items saved before this existed still load.
    var forOthers: Bool?
    /// With `forOthers`: how much was for others; nil = all of it.
    var othersAmount: Double?
    /// With `forOthers`: who the share is for; nil = others in general.
    var personId: String?

    /// An expense marked Others.
    var isForOthers: Bool { kind == .expense && forOthers == true }
}
