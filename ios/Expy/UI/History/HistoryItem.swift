/// One History row: an entry, or a split shown as one card (my part plus
/// the partner share for someone else).
struct HistoryItem: Identifiable {
    let entry: Entry
    var partner: Entry?

    var id: String { entry.id }

    /// Rows for a section: the two halves of a split become one row, kept
    /// where the first half falls. `splits` holds both live halves (mine
    /// first) by split id, so a filtered list still shows the whole split.
    static func rows(_ list: [Entry], splits: [String: [Entry]]) -> [HistoryItem] {
        var seen = Set<String>()
        return list.compactMap { e in
            guard let sid = e.splitId, let pair = splits[sid], pair.count > 1 else { return HistoryItem(entry: e) }
            guard seen.insert(sid).inserted else { return nil }
            return HistoryItem(entry: pair[0], partner: pair[1])
        }
    }

    /// Live split halves by split id, mine first.
    static func splits(in entries: [Entry]) -> [String: [Entry]] {
        Dictionary(grouping: entries.filter { $0.splitId != nil && $0.deletedAt == nil }, by: { $0.splitId ?? "" })
            .filter { $0.value.count > 1 }
            .mapValues { $0.sorted { !$0.forOthers && $1.forOthers } }
    }
}
