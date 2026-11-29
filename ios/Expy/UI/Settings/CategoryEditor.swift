import PhotosUI
import SwiftUI

/// Name, colour and icon for a debit or credit category. The icon can be an
/// emoji, an SF Symbol (searchable) or a photo (cropped square, ≤ 256 px),
/// optionally in greyscale to match the black and white theme.
struct CategoryEditor: View {
    let category: ExpenseCategory?
    /// Kind for a new category; an existing one keeps its own.
    var kind = TransactionKind.expense
    @State private var name = ""
    @State private var icon = CategoryIconSpec(colorHex: Defaults.categoryColors[0])
    /// A photo picked in this session, already cropped and compressed, not yet saved.
    @State private var pendingPhoto: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var loadingPhoto = false
    @Environment(\.dismiss) private var dismiss

    private var preview: CategoryIconSpec {
        var spec = icon
        if spec.kind == .image, let pendingPhoto, let file = CategoryIconPreview.file(for: pendingPhoto) { spec.imageFile = file }
        return spec
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 12) {
                        CategoryCircle(spec: preview, size: 52)
                        TextField("Category name", text: $name).fieldStyle()
                    }
                    ColorChoices(selection: $icon.colorHex)
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(text: "Icon")
                        Pills(options: [(CategoryIconKind.emoji, "Emoji"), (.symbol, "Symbol"), (.image, "Photo")], selection: $icon.kind)
                        switch icon.kind {
                        case .emoji:
                            EmojiChoices(selection: $icon.emoji)
                        case .symbol:
                            SymbolChoices(selection: $icon.symbolName, colorHex: icon.colorHex)
                        case .image:
                            PhotosPicker(selection: $photoItem, matching: .images) {
                                Label(loadingPhoto ? "Preparing…" : (hasPhoto ? "Choose another photo" : "Choose from Photos"),
                                      systemImage: "photo.on.rectangle")
                                    .font(.tBodySemibold)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .background(RoundedRectangle(cornerRadius: 14).fill(Theme.raised))
                            }
                            .disabled(loadingPhoto)
                            Text("Cropped to a square and kept small (256 px).").font(.tFootnote).foregroundStyle(Theme.sub)
                        }
                        Toggle(isOn: $icon.monochrome) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Monochrome").font(.tBody)
                                Text("Show the icon in black and white").font(.tFootnote).foregroundStyle(Theme.sub)
                            }
                        }
                        .tint(Theme.positive)
                    }
                }
                .padding(Theme.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: category == nil ? "Add category" : "Save", action: save)
                    .disabled(!canSave)
                    .padding(.horizontal, Theme.gutter).padding(.bottom, 8)
            }
            .navigationTitle(category == nil ? (kind == .credit ? "New credit category" : "New debit category") : "Edit category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel", action: cancel).tint(Theme.sub) } }
        }
        .presentationBackground(Theme.card)
        .onAppear(perform: load)
        .onChange(of: photoItem) { _, item in loadPhoto(item) }
        .onDisappear { CategoryIconPreview.clear() }
    }

    private var hasPhoto: Bool { pendingPhoto != nil || icon.imageFile != nil }

    private var canSave: Bool {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        switch icon.kind {
        case .emoji: return true
        case .symbol: return icon.symbolName != nil
        case .image: return hasPhoto
        }
    }

    private func load() {
        if let category {
            name = category.name
            icon = CategoryIconSpec(category)
        } else {
            icon.colorHex = Defaults.categoryColors.randomElement() ?? icon.colorHex
        }
        #if DEBUG
        if Demo.has("-demoSymbols") { icon.kind = .symbol; icon.symbolName = "fork.knife" }
        #endif
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        loadingPhoto = true
        Task {
            defer { loadingPhoto = false }
            guard let data = try? await item.loadTransferable(type: Data.self) else {
                ToastCenter.shared.error("Couldn't load that photo")
                return
            }
            let icon = await Task.detached(priority: .userInitiated) { CategoryIconStore.makeIcon(from: data) }.value
            guard let icon else {
                ToastCenter.shared.error("Couldn't use that photo")
                return
            }
            pendingPhoto = icon
        }
    }

    private func cancel() { dismiss() }

    private func save() {
        var spec = icon
        if spec.kind == .image, let pendingPhoto { spec.imageFile = CategoryIconStore.save(pendingPhoto) }
        if spec.kind != .image { spec.imageFile = nil }
        if spec.kind != .symbol { spec.symbolName = nil }
        DataStore.shared.saveCategory(id: category?.id, kind: category?.kind ?? kind,
                                      name: String(name.trimmingCharacters(in: .whitespaces).prefix(40)), icon: spec)
        dismiss()
    }
}
