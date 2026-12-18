import Foundation
import SwiftData

/// V6 plus split groups and their bills, Dec 2026. The V6 models carry over
/// unchanged (same classes); only the two group models are new.
enum SchemaV7: VersionedSchema {
    static let versionIdentifier = Schema.Version(7, 0, 0)
    static var models: [any PersistentModel.Type] {
        SchemaV6.models + [ExpenseGroup.self, GroupBill.self]
    }
}
