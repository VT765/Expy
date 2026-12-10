/// How an expense marked Others is shared.
enum SplitMode: String, CaseIterable, Identifiable {
    /// All of it is theirs (shared evenly when there are several people).
    case all
    /// Everyone pays the same, me included.
    case equal
    /// Each person's share typed on the calculator pad.
    case custom

    var id: Self { self }

    var title: String {
        switch self {
        case .all: "All theirs"
        case .equal: "Split equally"
        case .custom: "Custom"
        }
    }
}
