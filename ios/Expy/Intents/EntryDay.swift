import AppIntents
import Foundation

/// When it happened, as on Home's Today ▾ menu.
enum EntryDay: String, AppEnum {
    case today, yesterday
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Date"
    static var caseDisplayRepresentations: [EntryDay: DisplayRepresentation] = [
        .today: DisplayRepresentation(title: "Today", image: .init(systemName: "sun.max")),
        .yesterday: DisplayRepresentation(title: "Yesterday", image: .init(systemName: "moon")),
    ]

    /// Now, or the same time yesterday.
    var date: Date {
        self == .today ? .now : Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
    }
}
