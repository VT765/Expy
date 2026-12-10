import Foundation

/// Home's split panel: who an Others expense was for, and each share.
/// Shares live in `personId`/`othersAmount` (the first) and `extraShares`.
extension TapModel {
    /// Everyone in the split, in order; the first may be nil (others in general).
    var splitPeople: [String?] { [personId] + extraShares.map(\.personId) }

    func isInSplit(_ id: String) -> Bool { splitPeople.contains(id) }

    /// Adds someone to the split, or takes them out.
    func toggleSplitPerson(_ id: String) {
        Haptics.selection()
        padTarget = nil
        if personId == id {
            if extraShares.isEmpty {
                personId = nil
            } else {
                let next = extraShares.removeFirst()
                personId = next.personId
                othersAmount = next.text
            }
        } else if let i = extraShares.firstIndex(where: { $0.personId == id }) {
            extraShares.remove(at: i)
        } else if personId == nil && extraShares.isEmpty {
            personId = id
        } else {
            guard extraShares.count < 14 else { return }
            extraShares.append(ShareLine(personId: id))
        }
        refillSplit()
    }

    func setSplitMode(_ mode: SplitMode) {
        guard mode != splitMode else { return }
        Haptics.selection()
        splitMode = mode
        if mode == .custom {
            padTarget = 0
            if splitPeople.count == 1, othersAmount.isEmpty { othersAmount = AmountInput.trimmed(value) }
        } else {
            padTarget = nil
        }
        refillSplit()
    }

    /// Points the calculator pad at one share (nil: back to the amount).
    func editShare(_ index: Int?) {
        Haptics.selection()
        padTarget = index
        if index != nil && splitMode != .custom {
            splitMode = .custom
            if splitPeople.count == 1, othersAmount.isEmpty { othersAmount = AmountInput.trimmed(value) }
        }
    }

    func shareText(_ i: Int) -> String { i == 0 ? othersAmount : extraShares.indices.contains(i - 1) ? extraShares[i - 1].text : "" }

    func setShare(_ i: Int, _ text: String) {
        if i == 0 { othersAmount = text } else if extraShares.indices.contains(i - 1) { extraShares[i - 1].text = text }
    }

    /// Fills the shares for All theirs and Split equally from the amount.
    func refillSplit() {
        guard forOthers else { return }
        let n = splitPeople.count
        let each: String
        switch splitMode {
        case .custom: return
        case .all: each = n == 1 || value <= 0 ? "" : AmountInput.trimmed(OthersSplit.theirShare(total: value, people: n))
        case .equal: each = value <= 0 ? "" : AmountInput.trimmed(OthersSplit.equalShare(total: value, people: n))
        }
        for i in 0..<n { setShare(i, each) }
    }

    func clearSplit() {
        othersAmount = ""
        personId = nil
        extraShares = []
        splitMode = .all
        padTarget = nil
    }
}
