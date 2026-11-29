import Foundation

/// Normalises notes into words the predictor can count: lowercase, no
/// accents or digits, simple plurals folded ("groceries" → "grocery",
/// "bills" → "bill"), and each pair of neighbours joined too, so
/// "pani puri" also matches "panipuri".
enum NoteTokenizer {
    static func normalized(_ note: String) -> String {
        tokens(note, joinPairs: false).joined(separator: " ")
    }

    static func tokens(_ note: String, joinPairs: Bool = true) -> [String] {
        let words = note.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .split { !$0.isLetter }
            .map { singular(String($0)) }
            .filter { $0.count >= 2 }
        guard joinPairs, words.count > 1 else { return words }
        return words + zip(words, words.dropFirst()).map { $0 + $1 }
    }

    private static func singular(_ w: String) -> String {
        if w.count > 4 && w.hasSuffix("ies") { return String(w.dropLast(3)) + "y" }
        if w.count > 3 && w.hasSuffix("s") && !w.hasSuffix("ss") && !w.hasSuffix("us") { return String(w.dropLast()) }
        return w
    }
}
