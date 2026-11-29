import Foundation

/// Words in a note that mean the money was spent on family, so the Tap
/// screen switches to "Others" on its own (one tap on Me undoes it).
enum RelationWords {
    static let words: Set<String> = ["bhai", "bhaiya", "bhaiyya", "didi", "mummy", "mumma", "mom", "papa", "dad"]

    /// True when the note mentions one of the words as a whole word ("Recharge bhai", "dad's medicine").
    static func matches(_ note: String) -> Bool {
        note.lowercased()
            .split { !$0.isLetter }
            .contains { w in words.contains(String(w)) || (w.hasSuffix("s") && words.contains(String(w.dropLast()))) }
    }
}
