/// One category's slice of my spending this cycle.
struct CategoryShare: Equatable, Identifiable, Sendable {
    let categoryId: String
    let total: Double
    /// 0…1 of the cycle's spending.
    let share: Double
    var id: String { categoryId }
}
