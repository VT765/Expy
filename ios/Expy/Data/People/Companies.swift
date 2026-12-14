import Foundation

/// Which people are companies (Valtora, an employer that pays you back).
/// A company is a person with a mark: an expense for it is its share, and
/// its payment settles it, like anyone else. Kept as a list of person ids
/// in user defaults (`key`), so the store needs no new column.
enum Companies {
    static let key = "companyPersonIds"

    static func ids(_ raw: String) -> Set<String> {
        Set(raw.split(separator: ",").map(String.init).filter { !$0.isEmpty })
    }

    /// `raw` with `id` added or taken out.
    static func toggling(_ id: String, in raw: String) -> String {
        var set = ids(raw)
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        return set.sorted().joined(separator: ",")
    }
}
