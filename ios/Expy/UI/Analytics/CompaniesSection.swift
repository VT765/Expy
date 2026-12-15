import SwiftUI

/// 2 · Each company: spent for it, paid back, and what it still owes you
/// (green), with a bar for how much has come back. A company is a person
/// marked "Company" on their page.
struct CompaniesSection: View {
    let lines: [MoneyLines.Company]
    let open: (String) -> Void

    var body: some View {
        AnalyticsCard(title: "Companies", caption: "to be paid back", padded: false) {
            ForEach(lines) { c in
                Button { open(c.id) } label: { row(c) }
                    .buttonStyle(RowPressStyle())
                if c.id != lines.last?.id {
                    Rectangle().fill(Theme.well).frame(height: 0.5).padding(.leading, 64)
                }
            }
        }
    }

    private func row(_ c: MoneyLines.Company) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "building.2")
                    .font(.app(15, .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Theme.raised))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(c.name).font(.app(16, .semibold)).foregroundStyle(Theme.ink)
                    Text("Spent \(Fmt.money(c.spent)) · paid back \(Fmt.money(c.paidBack))")
                        .font(.app(12.5, .regular)).foregroundStyle(Theme.sub).monospacedDigit()
                }
                Spacer(minLength: 8)
                if c.owed > 0.004 {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(Fmt.money(c.owed)).font(.app(16, .semibold)).monospacedDigit().foregroundStyle(Theme.positive)
                        Text("owes you").font(.app(11, .medium)).foregroundStyle(Theme.positive)
                    }
                } else {
                    Text("Settled").font(.app(12, .semibold)).foregroundStyle(Theme.sub)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(Theme.raised))
                }
            }
            if c.spent > 0 {
                ProgressView(value: min(c.paidBack, c.spent), total: c.spent)
                    .tint(Theme.ink)
                    .padding(.leading, 48)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows \(c.name)'s entries and Settle up")
    }
}
