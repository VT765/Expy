import Foundation

/// One spreadsheet row; `type` is "Expense", "Credit", "Repayment", "Lent"
/// or "Transfer". `forWhom` is "Me" or "Others" for expenses ("Others · Rahul"
/// when the share is someone's), and who paid for a repayment.
struct ExportRow {
    let date: Date, time: String, type: String, category: String, account: String, note: String
    let amount: Double
    var forWhom = ""

    /// An expense counted as my spending.
    var isMine: Bool { type == "Expense" && !forWhom.hasPrefix("Others") }
    var isForOthers: Bool { type == "Expense" && forWhom.hasPrefix("Others") }
}
