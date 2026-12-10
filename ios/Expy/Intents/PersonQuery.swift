import AppIntents

struct PersonQuery: EntityQuery {
    @MainActor
    func entities(for identifiers: [String]) async throws -> [PersonEntity] {
        try await suggestedEntities().filter { identifiers.contains($0.id) }
    }

    /// Everyone in People, in their order.
    @MainActor
    func suggestedEntities() async throws -> [PersonEntity] {
        DataStore.shared.activePeople.map { PersonEntity(id: $0.id, name: $0.name) }
    }
}
