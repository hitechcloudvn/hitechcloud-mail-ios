import ImageIO
import UIKit

/// A picture's bytes as an image ready to draw at an avatar's size: ImageIO decodes it
/// straight to the size, so a large picture is never decoded whole and scaled down. Call
/// it off the main actor.
nonisolated enum AvatarImage {
    /// An image whose shorter side is `pixels` (or less, for a smaller picture), keeping
    /// its proportions and orientation, decoded now so drawing it costs nothing. Nil for
    /// bytes that are not an image.
    static func decoded(_ bytes: Data, pixels: UInt32) -> UIImage? {
        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(bytes as CFData, options), CGImageSourceGetCount(source) > 0,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0
        else { return nil }
        // The longest side that makes the shorter one `pixels`, never past the picture's own.
        let shortest = min(width, height)
        let longest = max(width, height)
        let side = min(longest, Int((Double(pixels) * Double(longest) / Double(shortest)).rounded(.up)))
        let thumbnail = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: max(side, 1),
        ] as CFDictionary
        let isDeepGray = properties[kCGImagePropertyColorModel] as? String == kCGImagePropertyColorModelGray as String
            && (properties[kCGImagePropertyDepth] as? Int ?? 8) > 8
        guard let image = isDeepGray
            ? wholeThenScaled(source, longest: max(side, 1))
            : CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnail)
        else { return nil }
        return UIImage(cgImage: fittingCircle(image) ?? trimmingFrame(image) ?? image, scale: 1, orientation: .up)
    }

    /// The image decoded whole, then drawn at its size: ImageIO's thumbnail of a 16-bit gray
    /// picture (some sites' icons) has only its first row when its width is not a multiple
    /// of 4, and is empty below.
    private static func wholeThenScaled(_ source: CGImageSource, longest: Int) -> CGImage? {
        guard let whole = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let scale = min(Double(longest) / Double(max(whole.width, whole.height)), 1)
        let width = max(Int((Double(whole.width) * scale).rounded()), 1)
        let height = max(Int((Double(whole.height) * scale).rounded()), 1)
        guard let context = canvas(width: width, height: height) else { return nil }
        context.interpolationQuality = .high
        context.draw(whole, in: CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()
    }

    private static func canvas(width: Int, height: Int) -> CGContext? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
    }

    /// How much wider than the mark the circle it is fitted in is, so it does not touch it.
    static let markRoom = 1.06
    /// The most a picture is made smaller to fit: past it (a long wordmark) the mark would be
    /// too small to read.
    static let mostShrunk = 2.0

    /// A mark on a plain background (a wordmark on white) whose ends an avatar's circle would
    /// cut off: the image with more of its background around it, so the whole mark shows. Nil
    /// when nothing would be cut, when the edge is not one colour or clear all round (a photo),
    /// or when the picture fills the circle's edge (an app icon, made to be cut).
    static func fittingCircle(_ image: CGImage) -> CGImage? {
        let width = image.width, height = image.height
        guard width >= 8, height >= 8, let context = canvas(width: width, height: height) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let data = context.data else { return nil }
        let row = context.bytesPerRow
        let pixels = data.bindMemory(to: UInt8.self, capacity: row * height)
        let ground = (0..<4).map { Int(pixels[$0]) }
        guard ground[3] == 255 || ground[3] == 0 else { return nil }
        func isGround(_ x: Int, _ y: Int) -> Bool {
            let i = y * row + x * 4
            for channel in 0..<4 where abs(Int(pixels[i + channel]) - ground[channel]) > tolerance { return false }
            return true
        }
        for x in 0..<width where !isGround(x, 0) || !isGround(x, height - 1) { return nil }
        for y in 0..<height where !isGround(0, y) || !isGround(width - 1, y) { return nil }

        let middleX = Double(width) / 2, middleY = Double(height) / 2
        let radius = Double(min(width, height)) / 2
        let steps = 180
        let onGround = (0..<steps).count { step in
            let angle = Double(step) / Double(steps) * 2 * .pi
            return isGround(Int(middleX + cos(angle) * (radius - 1)), Int(middleY + sin(angle) * (radius - 1)))
        }
        guard onGround * 2 > steps else { return nil }

        var mark: [(x: Double, y: Double)] = []
        var isCut = false
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            // Only a row's two ends can be the farthest from the middle.
            guard let first = (0..<width).first(where: { !isGround($0, y) }),
                  let last = (0..<width).last(where: { !isGround($0, y) })
            else { continue }
            minX = min(minX, first); maxX = max(maxX, last)
            minY = min(minY, y); maxY = max(maxY, y)
            for x in [first, last] {
                let point = (x: Double(x) + 0.5, y: Double(y) + 0.5)
                mark.append(point)
                if hypot(point.x - middleX, point.y - middleY) > radius { isCut = true }
            }
        }
        guard isCut else { return nil }
        let markX = Double(minX + maxX + 1) / 2, markY = Double(minY + maxY + 1) / 2
        let reach = mark.map { hypot($0.x - markX, $0.y - markY) }.max() ?? 0
        let side = Int((2 * reach * markRoom).rounded(.up))
        guard Double(side) <= Double(min(width, height)) * mostShrunk, let fitted = canvas(width: side, height: side) else { return nil }
        if ground[3] == 255 {
            fitted.setFillColor(red: CGFloat(ground[0]) / 255, green: CGFloat(ground[1]) / 255, blue: CGFloat(ground[2]) / 255, alpha: 1)
            fitted.fill(CGRect(x: 0, y: 0, width: side, height: side))
        }
        // Rows were read top down; the context's y goes up.
        let x = (Double(side) / 2 - markX).rounded()
        let y = (Double(side) / 2 - (Double(height) - markY)).rounded()
        fitted.draw(image, in: CGRect(x: x, y: y, width: Double(width), height: Double(height)))
        return fitted.makeImage()
    }

    /// The most of a side a frame may take: past it, what is inside is a mark on a
    /// background (a wordmark on black), not a round logo in a square.
    static let maxFrame = 0.15
    /// How far a channel may stray (of 255) and still be the frame's colour (JPEG noise).
    static let tolerance = 24

    /// A logo drawn as a circle inside a slightly larger square of one colour (GitHub's
    /// white circle on black) shows that colour as an uneven rim once cut round: the image
    /// cut to what is inside the frame, made square around its middle. Nil when there is
    /// no such frame: an edge that is not one opaque colour (a photo, a transparent logo),
    /// nothing inside it, a frame wider than `maxFrame`, or an inside far from square.
    static func trimmingFrame(_ image: CGImage) -> CGImage? {
        let width = image.width, height = image.height
        guard width >= 8, height >= 8 else { return nil }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        let frame = Array(pixels[0..<4])
        guard frame[3] == 255 else { return nil }
        func isFrame(_ x: Int, _ y: Int) -> Bool {
            let i = (y * width + x) * 4
            return (0..<4).allSatisfy { abs(Int(pixels[i + $0]) - Int(frame[$0])) <= tolerance }
        }
        for x in 0..<width where !isFrame(x, 0) || !isFrame(x, height - 1) { return nil }
        for y in 0..<height where !isFrame(0, y) || !isFrame(width - 1, y) { return nil }
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where !isFrame(x, y) {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY else { return nil }
        let insideWidth = maxX - minX + 1, insideHeight = maxY - minY + 1
        guard Double(insideWidth) >= Double(width) * (1 - 2 * maxFrame),
              Double(insideHeight) >= Double(height) * (1 - 2 * maxFrame),
              abs(insideWidth - insideHeight) <= max(insideWidth, insideHeight) / 10
        else { return nil }
        let side = max(insideWidth, insideHeight)
        let x = min(max(minX + (insideWidth - side) / 2, 0), width - side)
        let y = min(max(minY + (insideHeight - side) / 2, 0), height - side)
        // Bitmap rows run top down, as CGImage's cropping does.
        return image.cropping(to: CGRect(x: x, y: y, width: side, height: side))
    }
}
