import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import Expy

/// Photo icons are cropped square, at most 256 px and small.
struct CategoryIconStoreTests {
    private func jpeg(width: Int, height: Int) throws -> Data {
        let ctx = try #require(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                         space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.setFillColor(red: 0.9, green: 0.4, blue: 0.2, alpha: 1)
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try #require(ctx.makeImage())
        let out = NSMutableData()
        let dest = try #require(CGImageDestinationCreateWithData(out, UTType.jpeg.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(dest, image, nil)
        #expect(CGImageDestinationFinalize(dest))
        return out as Data
    }

    @Test func cropsToSquareAndShrinks() throws {
        let icon = try #require(CategoryIconStore.makeIcon(from: jpeg(width: 1600, height: 900)))
        let source = try #require(CGImageSourceCreateWithData(icon as CFData, nil))
        let props = try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        #expect(props[kCGImagePropertyPixelWidth] as? Int == 256)
        #expect(props[kCGImagePropertyPixelHeight] as? Int == 256)
        #expect(icon.count < 40_000)
    }

    @Test func smallPhotosAreNotEnlarged() throws {
        let icon = try #require(CategoryIconStore.makeIcon(from: jpeg(width: 120, height: 200)))
        let source = try #require(CGImageSourceCreateWithData(icon as CFData, nil))
        let props = try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        #expect(props[kCGImagePropertyPixelWidth] as? Int == 120)
        #expect(props[kCGImagePropertyPixelHeight] as? Int == 120)
    }

    @Test func rejectsNonImages() {
        #expect(CategoryIconStore.makeIcon(from: Data("not an image".utf8)) == nil)
    }
}
