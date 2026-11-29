import Foundation

/// Keeps the predictor trained on your entries (since the last reset) and
/// your corrections, rebuilding it only when entries change.
@MainActor
final class CategoryLearning {
    static let shared = CategoryLearning()
    private static let sinceKey = "categoryLearningSince"
    private static let correctionsKey = "categoryCorrections"

    private let defaults: UserDefaults
    private var cache: (stamp: String, predictor: CategoryPredictor)?

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private var since: Date { defaults.object(forKey: Self.sinceKey) as? Date ?? .distantPast }

    /// note (normalised) → category id → correction weight.
    private var corrections: [String: [String: Double]] {
        get { defaults.dictionary(forKey: Self.correctionsKey) as? [String: [String: Double]] ?? [:] }
        set { defaults.set(newValue, forKey: Self.correctionsKey) }
    }

    func predict(_ note: String, kind: TransactionKind) -> CategoryPrediction? {
        guard kind != .transfer, !note.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        let candidates = Set(DataStore.shared.categories(kind).map(\.id))
        return predictor().predict(note, among: candidates)
    }

    /// You picked a different category than predicted (or changed it later): learn it with extra weight.
    func recordCorrection(note: String, categoryId: String) {
        let key = NoteTokenizer.normalized(note)
        guard !key.isEmpty else { return }
        var all = corrections
        all[key, default: [:]][categoryId, default: 0] += CategoryPredictor.correctionWeight
        corrections = all
        cache = nil
    }

    /// Forgets everything learned; only the built-in keywords remain.
    func reset(now: Date = .now) {
        defaults.set(now, forKey: Self.sinceKey)
        defaults.removeObject(forKey: Self.correctionsKey)
        cache = nil
    }

    private func predictor() -> CategoryPredictor {
        let store = DataStore.shared
        let start = since
        let entries = store.fetch(Entry.self, #Predicate { $0.deletedAt == nil && $0.createdAt >= start && $0.note != "" })
        let stamp = "\(entries.count)-\(entries.map(\.updatedAt).max()?.timeIntervalSince1970 ?? 0)"
        if let cache, cache.stamp == stamp { return cache.predictor }
        var p = CategoryPredictor()
        for e in entries where !e.isTransfer { p.learn(note: e.note, categoryId: e.categoryId) }
        for (note, categories) in corrections {
            for (category, weight) in categories { p.learn(note: note, categoryId: category, weight: weight) }
        }
        cache = (stamp, p)
        return p
    }
}
