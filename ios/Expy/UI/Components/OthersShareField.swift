import SwiftData
import SwiftUI

/// Compact "For others ₹ ___" row shown once Others is picked: how much of
/// `total` was spent on others. Empty means all of it; a smaller amount
/// splits the entry into my part and theirs. Must be above ₹0 and no more
/// than the total; the reason shows in red underneath. With a `personId`
/// binding, "For others" becomes a menu of people to split with. Half fills
/// in an even split. With an `extra` binding, "+" adds more people, each
/// with their own row and share, and Half becomes Equal (everyone, me
/// included, pays the same). Used by Tap, the edit card and bank-message
/// review (one person only).
struct OthersShareField: View {
    let total: Double
    @Binding var text: String
    var focused: FocusState<Bool>.Binding
    var personId: Binding<String?>?
    /// People beyond the first, when splitting with several is allowed.
    var extra: Binding<[ShareLine]>?
    /// Caps the extra rows' height (they scroll past it), for Tap's tight screen.
    var extraMaxHeight: CGFloat?
    @Query(filter: #Predicate<Person> { $0.deletedAt == nil }) private var people: [Person]

    private var value: Double { AmountInput.value(text) }
    private var lines: [ShareLine] { extra?.wrappedValue ?? [] }
    private var several: Bool { !lines.isEmpty }
    private var shareValues: [Double?] {
        [text.isEmpty ? nil : value] + lines.map { $0.text.isEmpty ? nil : AmountInput.value($0.text) }
    }
    private var error: String? {
        OthersSplit.error(total: total, shares: shareValues, people: [personId?.wrappedValue] + lines.map(\.personId))
    }
    /// Everyone already in the split, so each menu offers only the rest.
    private var usedIds: Set<String> { Set(([personId?.wrappedValue] + lines.map(\.personId)).compactMap { $0 }) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
          VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "person.2")
                    .font(.app(13, .semibold))
                    .foregroundStyle(Theme.sub)
                    .accessibilityHidden(true)
                Group {
                    if let personId {
                        PersonMenu(personId: personId, excluded: usedIds).tint(Theme.ink)
                    } else {
                        Text("For others")
                    }
                }
                .font(.app(13, .medium)).foregroundStyle(Theme.sub)
                Spacer(minLength: 8)
                if extra != nil {
                    Button("Add person", systemImage: "plus", action: addLine)
                        .labelStyle(.iconOnly)
                        .font(.app(12, .bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Theme.raised))
                        .buttonStyle(.plain)
                        .disabled(lines.count >= 14)
                        .accessibilityHint("Split this with one more person")
                }
                Button(several ? "Equal" : "Half", action: half)
                    .font(.app(12, .semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 9).frame(minHeight: 26)
                    .background(Capsule().fill(Theme.raised))
                    .buttonStyle(.plain)
                    .disabled(total <= 0)
                    .accessibilityLabel(several ? "Split equally between everyone" : "Split in half")
                Text("₹").font(.app(15, .semibold)).foregroundStyle(text.isEmpty ? Theme.faint : Theme.sub)
                    .accessibilityHidden(true)
                TextField("Amount for others", text: $text,
                          prompt: Text(total > 0 && !several ? AmountInput.display(AmountInput.trimmed(total)) : "0")
                            .foregroundStyle(Theme.faint))
                    .keyboardType(.decimalPad)
                    .focused(focused)
                    .font(.app(15, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.trailing)
                    // Hug the digits so the ₹ sits right beside them.
                    .fixedSize()
                    .frame(minWidth: 24, alignment: .trailing)
                    .accessibilityLabel("Amount spent on others, in rupees")
                    .accessibilityHint(several ? "" : "Leave empty if it was all for others")
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(error != nil ? Theme.danger : focused.wrappedValue ? Theme.sub : Theme.well, lineWidth: 1))
            .contentShape(.rect)
            .onTapGesture { focused.wrappedValue = true }
            if let extra, !lines.isEmpty {
                let rows = VStack(spacing: 6) {
                    ForEach(extra) { $line in
                        ExtraShareRow(line: $line, excluded: usedIds, focused: focused, remove: { removeLine(line.id) })
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                // Past one extra person on Tap, the rows scroll in a fixed box so
                // the number pad and Save stay on screen.
                if let extraMaxHeight, lines.count > 1 {
                    ScrollView { rows }
                        .frame(height: extraMaxHeight)
                        .scrollIndicators(.visible)
                        .defaultScrollAnchor(.bottom)
                } else {
                    rows
                }
            }
          }
            Text(caption)
                .font(.app(12, error != nil ? .semibold : .regular))
                .foregroundStyle(error != nil ? Theme.danger : Theme.sub)
                .padding(.leading, 4)
                .contentTransition(.opacity)
                .accessibilityLabel(error.map { "Error: \($0)" } ?? caption)
        }
        .animation(.snappy(duration: 0.2), value: error)
        .animation(.snappy(duration: 0.25), value: lines.map(\.id))
        // Same input rules as the amount (digits, one point, two decimals).
        .onChange(of: text) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { text = clean }
        }
    }

    /// Who the share is for, by name once a person is picked.
    private var whom: String {
        personId.flatMap { id in people.first { $0.id == id.wrappedValue }?.name } ?? "Others"
    }

    /// Their half, or with several people an equal share each, rounded down
    /// to the paisa (you keep the odd paise).
    private func half() {
        Haptics.selection()
        fillEqual()
    }

    private func fillEqual() {
        let each = AmountInput.trimmed(OthersSplit.equalShare(total: total, people: 1 + lines.count))
        text = total > 0 ? each : ""
        for i in lines.indices { extra?.wrappedValue[i].text = total > 0 ? each : "" }
    }

    /// Adds a row for one more person. If the shares were empty or an even
    /// split, everyone's share is evened out again to include them.
    private func addLine() {
        Haptics.selection()
        let even = AmountInput.trimmed(OthersSplit.equalShare(total: total, people: 1 + lines.count))
        let wasEven = shareValues.allSatisfy { $0 == nil } || ([text] + lines.map(\.text)).allSatisfy { $0 == even }
        extra?.wrappedValue.append(ShareLine())
        if wasEven { fillEqual() }
    }

    private func removeLine(_ id: UUID) {
        Haptics.soft()
        let even = AmountInput.trimmed(OthersSplit.equalShare(total: total, people: 1 + lines.count))
        let wasEven = ([text] + lines.map(\.text)).allSatisfy { $0 == even }
        extra?.wrappedValue.removeAll { $0.id == id }
        if wasEven { fillEqual() }
    }

    /// The error, or what will be saved.
    private var caption: String {
        if let error { return error }
        if several {
            let parts = OthersSplit.split(total: total, shares: shareValues)
            let names = [whom] + lines.map { l in people.first { $0.id == l.personId }?.name ?? "Others" }
            return (["Me \(Fmt.money(parts.mine))"] + zip(names, parts.shares).map { "\($0) \(Fmt.money($1))" })
                .joined(separator: " · ")
        }
        guard !text.isEmpty, total > 0, value < total else {
            return whom == "Others" ? "All of it is for others. Type less to split it." : "All of it is for \(whom). Type less to split it."
        }
        let parts = OthersSplit.split(total: total, others: value)
        return "Me \(Fmt.money(parts.mine)) · \(whom) \(Fmt.money(parts.others))"
    }
}

/// One more person in a split: who (a menu of people not yet in it), their
/// share and a remove button.
private struct ExtraShareRow: View {
    @Binding var line: ShareLine
    let excluded: Set<String>
    var focused: FocusState<Bool>.Binding

    let remove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button("Remove person", systemImage: "minus.circle.fill", action: remove)
                .labelStyle(.iconOnly)
                .font(.app(15))
                .foregroundStyle(Theme.faint)
                .buttonStyle(.plain)
                .frame(width: 22, height: 26)
            PersonMenu(personId: $line.personId, excluded: excluded.subtracting([line.personId].compactMap { $0 }), required: true)
                .font(.app(13, .medium))
                .tint(line.personId == nil ? Theme.highlight : Theme.ink)
            Spacer(minLength: 8)
            Text("₹").font(.app(15, .semibold)).foregroundStyle(line.text.isEmpty ? Theme.faint : Theme.sub)
                .accessibilityHidden(true)
            TextField("Share", text: $line.text, prompt: Text("0").foregroundStyle(Theme.faint))
                .keyboardType(.decimalPad)
                .focused(focused)
                .font(.app(15, .semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.trailing)
                .fixedSize()
                .frame(minWidth: 24, alignment: .trailing)
                .accessibilityLabel("Share in rupees")
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 40)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.well, lineWidth: 1))
        .onChange(of: line.text) { _, new in
            let clean = AmountInput.sanitized(new)
            if clean != new { line.text = clean }
        }
    }
}
