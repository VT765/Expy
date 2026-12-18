import SwiftUI

/// Top of the bank entry sheet: a band tinted red (spent) or green
/// (received) with the source, a Spent/Received switch and the amount,
/// editable in place.
struct BankAmountBand: View {
    @Binding var kind: TransactionKind
    @Binding var amountText: String
    var focused: FocusState<Bool>.Binding
    let source: String
    let duplicate: Bool

    private var tint: Color { kind == .credit ? Theme.positive : Theme.danger }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "building.columns").accessibilityHidden(true)
                Text(source)
            }
            .font(.app(13, .semibold))
            .foregroundStyle(Theme.sub)
            .padding(.top, 28)

            HStack(spacing: 4) {
                ForEach([(TransactionKind.expense, "Spent"), (.credit, "Received")], id: \.0) { option in
                    Button {
                        Haptics.selection()
                        withAnimation(.snappy(duration: 0.25)) { kind = option.0 }
                    } label: {
                        Text(option.1)
                            .font(.app(14, .semibold))
                            .frame(width: 104, height: 36)
                            .background(Capsule().fill(kind == option.0 ? Theme.card : .clear))
                            .foregroundStyle(kind == option.0 ? Theme.ink : Theme.sub)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(kind == option.0 ? .isSelected : [])
                }
            }
            .padding(4)
            .background(Capsule().fill(Theme.raised.opacity(0.8)))

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("₹").font(.app(30, .semibold)).foregroundStyle(tint.opacity(0.8)).accessibilityHidden(true)
                TextField("0", text: $amountText)
                    .keyboardType(.decimalPad)
                    .focused(focused)
                    .font(.app(52, .bold)).monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .fixedSize()
                    .accessibilityLabel("Amount in rupees")
                Image(systemName: "pencil")
                    .font(.app(15, .semibold)).foregroundStyle(Theme.faint)
                    .padding(.leading, 6)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
            .onTapGesture { focused.wrappedValue = true }

            if duplicate {
                Label("This may already be in History", systemImage: "exclamationmark.triangle.fill")
                    .font(.app(13, .semibold)).foregroundStyle(Theme.warning)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 22)
        .background(
            LinearGradient(colors: [tint.opacity(0.16), tint.opacity(0.04)], startPoint: .top, endPoint: .bottom)
        )
        .animation(.easeOut(duration: 0.2), value: kind)
    }
}
