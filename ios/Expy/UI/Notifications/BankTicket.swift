import SwiftData
import SwiftUI

/// A bank message as a ticket: the source on top, the amount large, the
/// guessed category and account, then a torn edge and three actions —
/// set aside, change it, or log it as is.
struct BankTicket: View {
    let suggestion: Suggestion
    let category: ExpenseCategory?
    let log: () -> Void
    let edit: () -> Void
    let skip: () -> Void
    @Query(filter: #Predicate<Account> { $0.deletedAt == nil }) private var accounts: [Account]

    private var isCredit: Bool { suggestion.kind == .credit }
    private var tint: Color { isCredit ? Theme.positive : Theme.danger }

    private var source: String {
        [suggestion.bank, suggestion.last4.map { "••\($0)" }].compactMap { $0 }.joined(separator: " ")
    }

    private var accountName: String? {
        suggestion.accountId.flatMap { id in accounts.first { $0.id == id }?.name }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Label(source.isEmpty ? "Bank message" : source, systemImage: "building.columns")
                        .font(.app(12.5, .semibold))
                        .foregroundStyle(Theme.sub)
                    Spacer()
                    Text(suggestion.date, format: .relative(presentation: .numeric, unitsStyle: .abbreviated))
                        .font(.app(12.5)).foregroundStyle(Theme.faint)
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(isCredit ? "+" : "−")\(Fmt.money(suggestion.amount))")
                        .font(.app(30, .bold)).monospacedDigit()
                        .foregroundStyle(isCredit ? Theme.positive : Theme.ink)
                    Text(isCredit ? "received" : "spent").font(.app(14)).foregroundStyle(Theme.sub)
                }
                .accessibilityElement(children: .combine)
                if !suggestion.note.isEmpty {
                    Text(suggestion.note).font(.app(16, .semibold)).lineLimit(1)
                }
                HStack(spacing: 6) {
                    if let category {
                        TicketTag(text: category.name) { CategoryIcon(category: category, size: 14) }
                    }
                    if let accountName {
                        TicketTag(text: accountName) { Image(systemName: "creditcard").font(.app(11)) }
                    }
                    if suggestion.possibleDuplicate {
                        TicketTag(text: "Maybe logged") {
                            Image(systemName: "exclamationmark.triangle.fill").font(.app(11)).foregroundStyle(Theme.warning)
                        }
                    }
                }
            }
            .padding(16)
            .overlay(alignment: .leading) {
                Capsule().fill(tint).frame(width: 4).padding(.vertical, 18)
            }

            TicketPerforation()

            HStack(spacing: 8) {
                Button("Skip", systemImage: "xmark", action: skip)
                    .labelStyle(.iconOnly)
                    .font(.app(15, .semibold))
                    .foregroundStyle(Theme.sub)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Theme.raised))
                    .accessibilityLabel("Skip, don't log")
                Button(action: edit) {
                    Label("Edit", systemImage: "slider.horizontal.3")
                        .font(.app(15, .semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(Theme.raised))
                }
                .foregroundStyle(Theme.ink)
                Button(action: log) {
                    Label("Log it", systemImage: "checkmark")
                        .font(.app(15, .semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(Theme.accent))
                }
                .foregroundStyle(Theme.onAccent)
            }
            .buttonStyle(PressableStyle())
            .padding(12)
        }
        .background(RoundedRectangle(cornerRadius: 22).fill(Theme.card))
        .clipShape(.rect(cornerRadius: 22))
    }
}
