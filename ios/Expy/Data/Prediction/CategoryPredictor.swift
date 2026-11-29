import Foundation

/// On-device category prediction from a note: a small Naive Bayes over note
/// words (built-in keywords + your history, corrections counting triple),
/// plus exact matches on notes you've used before.
struct CategoryPredictor {
    /// Weight of a keyword from the built-in list, a normal entry and a correction.
    static let keywordWeight = 2.0
    static let entryWeight = 1.0
    static let correctionWeight = 3.0
    private static let smoothing = 0.05

    private var wordCounts: [String: [String: Double]] = [:]
    private var exactNotes: [String: [String: Double]] = [:]

    init(keywords: [String: [String]] = CategoryKeywords.all) {
        for (category, words) in keywords {
            for w in words { add(tokens: NoteTokenizer.tokens(w, joinPairs: false) + [NoteTokenizer.tokens(w, joinPairs: false).joined()],
                                 to: category, weight: Self.keywordWeight) }
        }
    }

    /// Learns one note → category (an entry, or a correction with `correctionWeight`).
    mutating func learn(note: String, categoryId: String, weight: Double = CategoryPredictor.entryWeight) {
        let tokens = NoteTokenizer.tokens(note)
        guard !tokens.isEmpty else { return }
        add(tokens: tokens, to: categoryId, weight: weight)
        exactNotes[NoteTokenizer.normalized(note), default: [:]][categoryId, default: 0] += weight
    }

    /// Best category among `candidates` (the categories of the entry's kind), or nil if the note says nothing useful.
    func predict(_ note: String, among candidates: Set<String>) -> CategoryPrediction? {
        guard !candidates.isEmpty else { return nil }
        // A note used before, mostly with one category, wins outright.
        if let seen = exactNotes[NoteTokenizer.normalized(note)]?.filter({ candidates.contains($0.key) }), !seen.isEmpty {
            let total = seen.values.reduce(0, +)
            if let best = seen.max(by: { $0.value < $1.value }), total >= 2, best.value / total >= 0.6 {
                return CategoryPrediction(categoryId: best.key, confidence: min(0.97, 0.8 + best.value / total * 0.17))
            }
        }
        let known = Set(NoteTokenizer.tokens(note)).filter { w in
            wordCounts[w].map { counts in counts.keys.contains { candidates.contains($0) } } ?? false
        }
        guard !known.isEmpty else { return nil }
        // Naive Bayes over words, each word's evidence normalised across the
        // candidate categories, so a category with few (or no) keywords, like
        // "Other", isn't favoured just for being small.
        let k = Double(candidates.count)
        var logScores: [String: Double] = [:]
        for c in candidates {
            var score = 0.0
            for w in known {
                let counts = wordCounts[w] ?? [:]
                let wordTotal = candidates.reduce(0) { $0 + (counts[$1] ?? 0) }
                score += log(((counts[c] ?? 0) + Self.smoothing) / (wordTotal + Self.smoothing * k))
            }
            logScores[c] = score
        }
        guard let top = logScores.max(by: { $0.value < $1.value }) else { return nil }
        let normaliser = logScores.values.reduce(0) { $0 + exp($1 - top.value) }
        return CategoryPrediction(categoryId: top.key, confidence: 1 / normaliser)
    }

    private mutating func add(tokens: [String], to category: String, weight: Double) {
        for t in Set(tokens) where t.count >= 2 {
            wordCounts[t, default: [:]][category, default: 0] += weight
        }
    }
}
