import SwiftUI

/// "Added to review: ₹1,950 to Manish Jadeja · 2 min ago", or a hint when
/// nothing has arrived yet, so you can tell what the automation did.
struct LastBankMessageRow: View {
    @State private var last = BankMessageLog.last

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let last {
                Text(last.result).font(.tBody).foregroundStyle(Theme.ink)
                Text(last.date.formatted(.relative(presentation: .named))).font(.tFootnote).foregroundStyle(Theme.sub)
            } else {
                Text("No bank message received yet").font(.tBody).foregroundStyle(Theme.ink)
                Text("If your automation ran, check that Message is set to Shortcut Input.")
                    .font(.tFootnote).foregroundStyle(Theme.sub)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.cardRadius).fill(Theme.card))
        .onAppear { last = BankMessageLog.last }
        .accessibilityElement(children: .combine)
    }
}
