import SwiftUI

/// "Today ▾": Today, Yesterday or a picked date, as a menu.
struct DateMenu: View {
    @Bindable var model: TapModel
    @State private var picking = false

    private var title: String {
        switch model.dateMode {
        case .today: "Today"
        case .yesterday: "Yesterday"
        case .pick: model.pickedDay.formatted(.dateTime.day().month(.abbreviated))
        }
    }

    var body: some View {
        Menu {
            Button("Today", systemImage: model.dateMode == .today ? "checkmark" : "sun.max") { choose(.today) }
            Button("Yesterday", systemImage: model.dateMode == .yesterday ? "checkmark" : "moon") { choose(.yesterday) }
            Button("Pick a date…", systemImage: "calendar") { picking = true }
        } label: {
            DetailPill(title: title)
        }
        .accessibilityLabel("Date: \(title)")
        .sheet(isPresented: $picking) {
            DatePickSheet(date: $model.pickedDay, done: usePickedDate)
        }
    }

    private func choose(_ mode: TapModel.DateMode) {
        Haptics.selection()
        model.dateMode = mode
    }

    private func usePickedDate() {
        model.dateMode = .pick
        picking = false
    }
}
