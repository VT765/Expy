import SwiftUI

/// One app notification: icon tile, title, message and how long ago, with
/// a dot while it's new. Swipe or long-press to remove.
struct NoticeRow: View {
    let notice: AppNotice
    let isNew: Bool
    let remove: () -> Void

    private var tint: Color { notice.kind == .budget ? Theme.warning : Theme.highlight }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: notice.symbol)
                .font(.app(16, .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10).fill(tint.opacity(0.14)))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(notice.title).font(.app(15, .semibold)).lineLimit(2)
                    Spacer(minLength: 8)
                    Text(notice.date, format: .relative(presentation: .numeric, unitsStyle: .narrow))
                        .font(.app(12)).foregroundStyle(Theme.faint)
                }
                Text(notice.body).font(.app(13.5)).foregroundStyle(Theme.sub).fixedSize(horizontal: false, vertical: true)
            }
            if isNew {
                Circle().fill(Theme.highlight).frame(width: 8, height: 8).padding(.top, 6)
                    .accessibilityLabel("New")
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 14)
        .contentShape(.rect)
        .contextMenu {
            Button("Remove", systemImage: "trash", role: .destructive, action: remove)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: "Remove", remove)
    }
}
