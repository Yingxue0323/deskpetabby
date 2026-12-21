import AppKit

// Compile the front portrait from the original three-view sheet into a macOS iconset.
let source = try Data(contentsOf: URL(fileURLWithPath: "Assets/3views.jpeg"))
let portrait = NSBitmapImageRep(data: source)!.cgImage!.cropping(
    to: CGRect(x: 100, y: 126, width: 224, height: 224)
)!
let folder = URL(fileURLWithPath: "build/DeskPet.iconset")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in 1...2 {
        let pixels = size * scale
        let canvas = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        canvas.scaleBy(x: CGFloat(pixels)/1024, y: CGFloat(pixels)/1024)
        let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
        let edge = CGPath(roundedRect: tile, cornerWidth: 183, cornerHeight: 183, transform: nil)
        canvas.addPath(edge)
        canvas.clip()
        canvas.interpolationQuality = .high
        canvas.draw(portrait, in: tile)
        let name = "icon_\(size)x\(size)" + (scale == 2 ? "@2x" : "") + ".png"
        let bitmap = NSBitmapImageRep(cgImage: canvas.makeImage()!)
        try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent(name))
    }
}
