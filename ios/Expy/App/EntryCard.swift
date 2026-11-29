/// Which card is open over the app for an entry.
enum EntryCard: Identifiable {
    case detail(Entry)
    case edit(Entry)

    var entry: Entry {
        switch self {
        case .detail(let e), .edit(let e): e
        }
    }

    var id: String {
        switch self {
        case .detail(let e): "detail-\(e.id)"
        case .edit(let e): "edit-\(e.id)"
        }
    }
}
