/// One History row: an entry, or a split shown as one card (my part plus
/// each person's share).
struct HistoryItem: Identifiable {
    let entry: Entry
    /// The other parts of a split: each person's share (`entry` is my part
    /// when there is one).
    var partners: [Entry] = []

    var id: String { entry.id }
    /// The first other part, for a split with one person.
    var partner: Entry? { partners.first }

    /// Rows for a section: the parts of a split become one row, kept where
    /// the first part falls. `splits` holds every live part (mine first) by
    /// split id, so a filtered list still shows the whole split.
    static func rows(_ list: [Entry], splits: [String: [Entry]]) -> [HistoryItem] {
        var seen = Set<String>()
        return list.compactMap { e in
            guard let sid = e.splitId, let group = splits[sid], group.count > 1 else { return HistoryItem(entry: e) }
            guard seen.insert(sid).inserted else { return nil }
            return HistoryItem(entry: group[0], partners: Array(group.dropFirst()))
        }
    }

    /// Live split parts by split id, mine first.
    static func splits(in entries: [Entry]) -> [String: [Entry]] {
        Dictionary(grouping: entries.filter { $0.splitId != nil && $0.deletedAt == nil }, by: { $0.splitId ?? "" })
            .filter { $0.value.count > 1 }
            .mapValues(DataStore.mineFirst)
    }
}
