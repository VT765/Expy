import AppIntents

/// Who an expense was for, as on Home's Me | Others.
enum SpentFor: String, AppEnum {
    case me, others
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "For"
    static var caseDisplayRepresentations: [SpentFor: DisplayRepresentation] = [
        .me: DisplayRepresentation(title: "Me", subtitle: "All of it was mine", image: .init(systemName: "person")),
        .others: DisplayRepresentation(title: "Others", subtitle: "For or split with people", image: .init(systemName: "person.2")),
    ]
}
