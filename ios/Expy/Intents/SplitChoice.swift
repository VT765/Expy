import AppIntents

/// How an Others expense is shared, as on Home's split panel.
enum SplitChoice: String, AppEnum {
    case allTheirs, equally, custom
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Split"
    static var caseDisplayRepresentations: [SplitChoice: DisplayRepresentation] = [
        .allTheirs: DisplayRepresentation(title: "All theirs", subtitle: "They owe all of it", image: .init(systemName: "arrow.right")),
        .equally: DisplayRepresentation(title: "Split equally", subtitle: "Everyone pays the same, you included", image: .init(systemName: "equal")),
        .custom: DisplayRepresentation(title: "Custom", subtitle: "Type each person's share", image: .init(systemName: "slider.horizontal.3")),
    ]
}
