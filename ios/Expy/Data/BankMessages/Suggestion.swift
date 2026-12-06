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
    /// With `forOthers`: more people's shares beyond `personId`'s (splitting
    /// one payment between several people). Nil for older saved items.
    var extraShares: [ExtraShare]?

    /// One more person's share of a split suggestion.
    struct ExtraShare: Codable, Equatable {
        var personId: String?
        var amount: Double
    }

    /// Every share: the first person's (nil amount = all of it), then the extra people's.
    var shares: [DataStore.Share] {
        [DataStore.Share(personId: personId, amount: othersAmount)]
            + (extraShares ?? []).map { DataStore.Share(personId: $0.personId, amount: $0.amount) }
    }

    /// An expense marked Others.
    var isForOthers: Bool { kind == .expense && forOthers == true }
}
