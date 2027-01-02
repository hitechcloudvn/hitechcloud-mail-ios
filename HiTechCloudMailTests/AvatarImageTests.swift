import Foundation
import ImageIO
import Testing
import UIKit
@testable import HiTechCloudMail

/// Pictures are decoded straight to the size an avatar draws, never whole.
struct AvatarImageTests {
    private func png(width: Int, height: Int) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).pngData { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    @Test func aLargePictureComesAtTheSizeAsked() throws {
        let image = try #require(AvatarImage.decoded(png(width: 1024, height: 512), pixels: 64))
        #expect(image.scale == 1)
        #expect(image.size.height == 64)
        #expect(image.size.width == 128)
    }

    @Test func aSmallPictureIsNeverMadeLarger() throws {
        let image = try #require(AvatarImage.decoded(png(width: 40, height: 40), pixels: 128))
        #expect(image.size == CGSize(width: 40, height: 40))
    }

    @Test func bytesThatAreNoImageGiveNothing() {
        #expect(AvatarImage.decoded(Data("not an image".utf8), pixels: 64) == nil)
        #expect(AvatarImage.decoded(Data(), pixels: 64) == nil)
    }

    /// A white circle inset by `inset` in a black square, as GitHub's icon is drawn.
    private func circleInSquare(side: Int, inset: Int) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).pngData { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: CGRect(x: inset, y: inset, width: side - 2 * inset, height: side - 2 * inset))
        }
    }

    @Test func aRoundLogoLosesTheSquareItWasDrawnIn() throws {
        let image = try #require(AvatarImage.decoded(circleInSquare(side: 120, inset: 6), pixels: 120))
        // Cut to the circle: 108 across, give or take its soft edge.
        #expect(abs(image.size.width - 108) <= 2)
        #expect(image.size.width == image.size.height)
    }

    @Test func aMarkOnAWideBackgroundIsLeftWhole() throws {
        // A small mark on black, as a wordmark is: the black is the picture, not a frame.
        let image = try #require(AvatarImage.decoded(circleInSquare(side: 120, inset: 40), pixels: 120))
        #expect(image.size == CGSize(width: 120, height: 120))
    }

    @Test func aPictureWithNoFrameIsLeftWhole() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100), format: format).pngData { context in
            for x in 0..<100 {
                UIColor(hue: Double(x) / 100, saturation: 0.6, brightness: 0.8, alpha: 1).setFill()
                context.fill(CGRect(x: x, y: 0, width: 1, height: 100))
            }
        }
        let image = try #require(AvatarImage.decoded(photo, pixels: 100))
        #expect(image.size == CGSize(width: 100, height: 100))
    }

    private func drawn(width: Int, height: Int, on ground: UIColor?, marks: [CGRect]) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).pngData { context in
            if let ground {
                ground.setFill()
                context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            }
            UIColor.systemGreen.setFill()
            for mark in marks { context.fill(mark) }
        }
    }

    @Test(arguments: [UIColor.white, nil])
    func aWordmarkTheCircleWouldCutIsShownWhole(ground: UIColor?) throws {
        // A name along the bottom, from edge to edge.
        let name = CGRect(x: 4, y: 90, width: 112, height: 16)
        let image = try #require(AvatarImage.decoded(drawn(width: 120, height: 120, on: ground, marks: [name]), pixels: 120))
        #expect(image.size.width == image.size.height)
        // The name's corners are inside the circle, whatever side the picture now has.
        #expect(image.size.width >= hypot(112, 16))
        #expect(image.size.width <= 240)
    }

    @Test func anAppIconWithClearCornersStillFillsTheCircle() throws {
        let icon = drawn(width: 120, height: 120, on: nil, marks: [CGRect(x: 2, y: 2, width: 116, height: 116)])
        let image = try #require(AvatarImage.decoded(icon, pixels: 120))
        #expect(image.size == CGSize(width: 120, height: 120))
    }

    @Test(arguments: [40, 128])
    func aSixteenBitGrayPictureIsDrawnToItsLastRow(pixels: UInt32) throws {
        // 57 across, as an old touch icon is: ImageIO's own thumbnail of it is empty below
        // its first row.
        let side = 57
        let samples = [UInt16](repeating: 0x6666, count: side * side)
        let provider = try #require(CGDataProvider(data: samples.withUnsafeBytes { Data($0) } as CFData))
        let gray = try #require(CGImage(
            width: side, height: side, bitsPerComponent: 16, bitsPerPixel: 16, bytesPerRow: side * 2,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider,
            decode: nil, shouldInterpolate: false, intent: .defaultIntent
        ))
        let bytes = NSMutableData()
        let file = try #require(CGImageDestinationCreateWithData(bytes as CFMutableData, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(file, gray, nil)
        #expect(CGImageDestinationFinalize(file))
        let image = try #require(AvatarImage.decoded(bytes as Data, pixels: pixels)?.cgImage)
        #expect(image.width == min(side, Int(pixels)))
        let context = try #require(CGContext(
            data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let drawn = try #require(context.data).bindMemory(to: UInt8.self, capacity: 1)
        #expect(drawn[(image.height - 1) * context.bytesPerRow + image.width / 2 * 4 + 3] == 255)
    }
}
