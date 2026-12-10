import Foundation

/// Pure helpers for Home's calculator pad: a sum typed as "250+120",
/// "1200÷3" or "500−10%". Each number follows the same rules as a plain
/// amount (≤ 9 rupee digits, ≤ 2 paise digits). Worked out left to right,
/// like a till: "100+50×2" is 300. A percent after + or − is a share of
/// the total so far ("500−10%" is 450); otherwise it is ÷100. Unit-tested.
enum AmountCalc {
    static let operators: Set<Character> = ["+", "−", "×", "÷"]

    /// Adds one key: a digit, "00", ".", an operator or "%".
    static func press(_ expr: String, _ key: String) -> String {
        if key.count == 1, let op = key.first, operators.contains(op) {
            guard let last = expr.last else { return expr }
            if operators.contains(last) { return String(expr.dropLast()) + key }
            if last == "." { return String(expr.dropLast()) + key }
            return expr + key
        }
        if key == "%" {
            let operand = lastOperand(expr)
            guard !operand.isEmpty, !operand.hasSuffix("%"), operand != "." else { return expr }
            return expr + "%"
        }
        if lastOperand(expr).hasSuffix("%") { return expr }
        let head = String(expr.dropLast(lastOperand(expr).count))
        var operand = lastOperand(expr)
        for ch in key { operand = AmountInput.press(operand, String(ch)) }
        return head + operand
    }

    /// Takes back the last key.
    static func backspace(_ expr: String) -> String { String(expr.dropLast()) }

    /// Whether this is a sum rather than a single number.
    static func isSum(_ expr: String) -> Bool { expr.contains { operators.contains($0) || $0 == "%" } }

    /// The total, or nil while there's nothing to work out.
    static func value(_ expr: String) -> Double? {
        var total: Double?
        var op: Character = "+"
        var number = ""
        func apply() {
            guard !number.isEmpty else { return }
            let percent = number.hasSuffix("%")
            let n = Double(percent ? String(number.dropLast()) : number) ?? 0
            guard let t = total else {
                total = percent ? n / 100 : n
                return
            }
            let operand = percent ? (op == "+" || op == "−" ? t * n / 100 : n / 100) : n
            switch op {
            case "+": total = t + operand
            case "−": total = t - operand
            case "×": total = t * operand
            default: total = operand == 0 ? t : t / operand
            }
        }
        for ch in expr {
            if operators.contains(ch) {
                apply()
                op = ch
                number = ""
            } else {
                number.append(ch)
            }
        }
        apply()
        return total.map { $0.rounded(toPlaces: 2) }
    }

    /// The amount to save: the sum's total as a plain amount string, or ""
    /// when it is zero, negative or too large.
    static func amount(_ expr: String) -> String {
        guard isSum(expr) else { return expr }
        guard let v = value(expr), v > 0, v < 1_000_000_000 else { return "" }
        return AmountInput.trimmed(v)
    }

    /// "1200÷3" → "1,200 ÷ 3", for the line above the amount.
    static func display(_ expr: String) -> String {
        var out = ""
        var number = ""
        func flush() {
            guard !number.isEmpty else { return }
            let percent = number.hasSuffix("%")
            let digits = percent ? String(number.dropLast()) : number
            out += (digits.isEmpty ? "" : AmountInput.display(digits)) + (percent ? "%" : "")
            number = ""
        }
        for ch in expr {
            if operators.contains(ch) {
                flush()
                out += " \(ch) "
            } else {
                number.append(ch)
            }
        }
        flush()
        return out
    }

    private static func lastOperand(_ expr: String) -> String {
        String(expr.reversed().prefix { !operators.contains($0) }.reversed())
    }
}
