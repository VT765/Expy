/// The predictor's best guess for a note.
struct CategoryPrediction: Equatable {
    let categoryId: String
    /// 0…1. Above `autoSelect` the Tap screen picks it for you; above `suggest` it's offered as a chip.
    let confidence: Double

    static let autoSelect = 0.8
    static let suggest = 0.4
}
