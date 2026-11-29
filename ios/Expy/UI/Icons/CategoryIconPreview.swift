import Foundation

/// Lets the editor preview a picked photo through the normal icon view
/// before it's saved: the data is written once to a temporary icon file.
@MainActor
enum CategoryIconPreview {
    private static var current: (data: Data, file: String)?

    static func file(for data: Data) -> String? {
        if let current, current.data == data { return current.file }
        clear()
        guard let file = CategoryIconStore.save(data) else { return nil }
        current = (data, file)
        return file
    }

    /// Deletes the preview file (the saved icon is a separate copy).
    static func clear() {
        CategoryIconStore.delete(current?.file)
        current = nil
    }
}
