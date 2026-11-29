import Foundation
import SwiftData

/// Current store: V5 plus people you split with, and on entries who a share
/// is for (`personId`), a link between the two halves of a split
/// (`splitId`) and repayments (`settlement`). Models live in their own files
/// as `SchemaV6` extensions; the app uses them via typealiases.
enum SchemaV6: VersionedSchema {
    static let versionIdentifier = Schema.Version(6, 0, 0)
    static var models: [any PersistentModel.Type] {
        [Entry.self, ExpenseCategory.self, Account.self, Budget.self, AppSettings.self, RecurringRule.self, Person.self]
    }
}
