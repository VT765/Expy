import Foundation

/// Reads an amount typed or spoken into a shortcut: "250", "₹1,200" or a
/// sum like "250+120" or "1200/3" (worked out like Home's calculator).
enum ShortcutAmount {
    static func value(_ text: String) -> Double? {
        var e = ""
        for ch in text.lowercased() {
            switch ch {
            case "0"..."9", ".": e.append(ch)
            case "+": e.append("+")
            case "-", "−", "–": e.append("−")
            case "*", "x", "×": e.append("×")
            case "/", "÷": e.append("÷")
            case "%": e.append("%")
            default: continue // ₹, commas, spaces, "rs"
            }
        }
        var expr = ""
        for ch in e { expr = AmountCalc.press(expr, String(ch)) }
        guard let v = AmountCalc.value(expr), v > 0, v < 1e9 else { return nil }
        return v
    }
}
