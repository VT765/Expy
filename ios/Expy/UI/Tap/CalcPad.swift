import SwiftUI

/// Home's calculator pad: digits, ".", "00", AC, %, ÷ × − + and delete
/// (hold to clear), with Save as the bottom-right key. Save works out a
/// sum first, so there's no "=" key.
///
///     AC  %  ÷  ⌫
///     7   8  9  ×
///     4   5  6  −
///     1   2  3  +
///     .   0  00 Save
struct CalcPad: View {
    @Bindable var model: TapModel
    let keyHeight: Double
    let canSave: Bool
    let save: () -> Void

    private static let rows = [["7", "8", "9", "×"], ["4", "5", "6", "−"], ["1", "2", "3", "+"]]
    private static let names = ["×": "Times", "−": "Minus", "+": "Plus", "÷": "Divide by", "%": "Percent"]

    var body: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                key("AC", fill: Theme.well, name: "Clear", action: clear)
                key("%")
                key("÷")
                NumPadKey(systemImage: "delete.left", accessibilityName: "Delete", height: keyHeight, minHeight: 30, fill: Theme.well,
                          action: model.backspaceCalc)
                    .simultaneousGesture(LongPressGesture(minimumDuration: 0.45).onEnded { _ in clear() })
                    .accessibilityHint("Hold to clear")
            }
            ForEach(Self.rows, id: \.self) { row in
                GridRow {
                    ForEach(row, id: \.self) { k in key(k) }
                }
            }
            GridRow {
                key(".", name: "Decimal point")
                key("0")
                key("00", name: "Double zero")
                CalcSaveKey(amount: model.value, justSaved: model.justSaved, height: keyHeight, action: save)
                    .disabled(!canSave && !model.justSaved)
                    .allowsHitTesting(!model.justSaved)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Calculator pad")
    }

    private func key(_ label: String, fill: Color? = nil, name: String? = nil, action: (() -> Void)? = nil) -> some View {
        let isOperator = Self.names[label] != nil
        return NumPadKey(label: label, accessibilityName: name ?? Self.names[label], height: keyHeight, minHeight: 30,
                         fill: fill ?? (isOperator ? Theme.well : Theme.raised)) {
            if let action { action() } else { model.pressCalc(label) }
        }
    }

    private func clear() {
        Haptics.soft()
        model.clearCalc()
    }
}
