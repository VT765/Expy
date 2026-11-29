import Foundation

/// What "Convert to Others" changed, kept so the last conversion can be
/// undone exactly.
struct CategoryConversion: Codable, Equatable {
    struct EntryBefore: Codable, Equatable {
        let id: String
        let categoryId: String
        let note: String
        let forOthers: Bool
    }

    let categoryId: String
    let categoryName: String
    let replacementId: String
    let entries: [EntryBefore]
    /// Recurring rules that pointed at the category.
    let ruleIds: [String]
    /// The category's budget was active and got removed with it.
    let budgetWasActive: Bool
    let date: Date
}
