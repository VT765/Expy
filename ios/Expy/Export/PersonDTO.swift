import Foundation

struct PersonDTO: Codable {
    var id: String, name: String, order: Int, updatedAt: Int64
    var deletedAt: Int64?

    init(_ p: Person) {
        id = p.id; name = p.name; order = p.order; updatedAt = p.updatedAt.epochMs; deletedAt = p.deletedAt?.epochMs
    }

    func apply(to p: Person) {
        p.name = name; p.order = order; p.updatedAt = Date(epochMs: updatedAt); p.deletedAt = deletedAt.map(Date.init(epochMs:))
    }

    func make() -> Person {
        let p = Person(id: id, name: name, order: order)
        apply(to: p)
        return p
    }
}
