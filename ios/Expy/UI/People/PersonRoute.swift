/// One person's balance and history: pushed from the People screen, or
/// shown as a sheet from Analytics.
struct PersonRoute: Hashable, Identifiable {
    let personId: String
    var id: String { personId }
}
