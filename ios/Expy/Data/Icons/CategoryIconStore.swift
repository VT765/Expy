import CoreGraphics
import Foundation
import ImageIO
import OSLog
import UniformTypeIdentifiers

/// Photo icons for categories: cropped square, at most 256 px, JPEG, stored
/// as files in Application Support/CategoryIcons (never inside database
/// rows), with decoded images cached for smooth scrolling.
enum CategoryIconStore {
    static let maxPixels = 256
    private static let cache = NSCache<NSString, CGImage>()
    private static let log = Logger(subsystem: "com.varunthacker.expy", category: "icons")

    static var folder: URL { URL.applicationSupportDirectory.appending(path: "CategoryIcons", directoryHint: .isDirectory) }

    static func url(_ file: String) -> URL { folder.appending(path: file) }

    /// Centre-crops to a square, shrinks to `maxPixels`, compresses to JPEG.
    static func makeIcon(from data: Data, maxPixels: Int = CategoryIconStore.maxPixels) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        // Decode a downsampled, upright copy first so a 48 MP photo never loads in full.
        let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                        kCGImageSourceCreateThumbnailWithTransform: true,
                                        kCGImageSourceThumbnailMaxPixelSize: maxPixels * 3]
        guard let decoded = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        let side = min(decoded.width, decoded.height)
        let crop = CGRect(x: (decoded.width - side) / 2, y: (decoded.height - side) / 2, width: side, height: side)
        guard let square = decoded.cropping(to: crop) else { return nil }
        let target = min(side, maxPixels)
        guard let context = CGContext(data: nil, width: target, height: target, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        context.interpolationQuality = .high
        context.draw(square, in: CGRect(x: 0, y: 0, width: target, height: target))
        guard let resized = context.makeImage() else { return nil }
        let out = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(out, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(dest, resized, [kCGImageDestinationLossyCompressionQuality: 0.75] as CFDictionary)
        return CGImageDestinationFinalize(dest) ? out as Data : nil
    }

    /// Saves icon JPEG data and returns its file name.
    static func save(_ jpeg: Data) -> String? {
        let name = "\(UUID().uuidString.lowercased()).jpg"
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try jpeg.write(to: url(name), options: .atomic)
            return name
        } catch {
            log.error("Saving icon failed: \(error)")
            return nil
        }
    }

    static func data(_ file: String) -> Data? { try? Data(contentsOf: url(file)) }

    static func delete(_ file: String?) {
        guard let file else { return }
        cache.removeObject(forKey: file as NSString)
        try? FileManager.default.removeItem(at: url(file))
    }

    /// The decoded icon, cached after the first read.
    static func image(_ file: String) -> CGImage? {
        if let hit = cache.object(forKey: file as NSString) { return hit }
        guard let source = CGImageSourceCreateWithURL(url(file) as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        cache.setObject(image, forKey: file as NSString)
        return image
    }

    /// Removes icon files no category points at any more (e.g. after an icon was replaced).
    static func prune(keeping used: Set<String>) {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        for f in files where !used.contains(f) { delete(f) }
    }
}
