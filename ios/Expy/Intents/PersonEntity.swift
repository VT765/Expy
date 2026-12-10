import AppIntents

/// A person in Expy for Shortcuts/Siri, plus two choices that aren't people:
/// "Others" (no one in particular) and "That's everyone" (stop adding).
struct PersonEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Person"
    static var defaultQuery = PersonQuery()
    static let othersId = "__others"
    static let doneId = "__done"

    let id: String
    let name: String

    var isPerson: Bool { id != Self.othersId && id != Self.doneId }

    var displayRepresentation: DisplayRepresentation {
        switch id {
        case Self.othersId: DisplayRepresentation(title: "Others", subtitle: "No one in particular", image: .init(systemName: "person.2"))
        case Self.doneId: DisplayRepresentation(title: "That's everyone", image: .init(systemName: "checkmark"))
        default: DisplayRepresentation(title: "\(name)", image: .init(systemName: "person.crop.circle"))
        }
    }

    static let others = PersonEntity(id: othersId, name: "Others")
    static let done = PersonEntity(id: doneId, name: "That's everyone")
}
