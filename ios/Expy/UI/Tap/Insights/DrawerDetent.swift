/// The insights drawer's resting heights.
enum DrawerDetent: Int, CaseIterable, Comparable, Sendable {
    /// Fills the free space above Save with today's total.
    case peek
    /// Today and last-7-days widgets.
    case half
    /// Every card, scrollable.
    case full

    static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }

    var name: String {
        switch self {
        case .peek: "Collapsed"
        case .half: "Half open"
        case .full: "Expanded"
        }
    }
}
