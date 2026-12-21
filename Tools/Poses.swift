import AppKit
import UniformTypeIdentifiers

@main struct Poses {
    static func main() throws {
        let root = URL(fileURLWithPath:CommandLine.arguments[1])
        let folder = root.appendingPathComponent("motion")
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        func read(_ url:URL) throws -> CGImage {
            try NSBitmapImageRep(data:Data(contentsOf:url))!.cgImage!
        }
        let lift = try read(URL(fileURLWithPath:"Assets/lift.png"))
        let jump = try read(URL(fileURLWithPath:"Assets/jump.png"))
        // Source crop, subject center, ground line and scale. Coordinates are in source pixels.
        var frames = [Int:CGImage]()
        func cut(_ id:Int,_ sheet:CGImage,_ box:[Int],_ mid:Int,_ bottom:Int,_ scale:Double) {
            let tile = sheet.cropping(to:CGRect(x:box[0],y:box[1],width:box[2],height:box[3]))!
            let ctx = CGContext(data:nil,width:640,height:360,bitsPerComponent:8,bytesPerRow:2560,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            ctx.interpolationQuality = .high
            ctx.draw(tile,in:CGRect(x:320-Double(mid-box[0])*scale,y:5+Double(bottom-box[1]-box[3])*scale,width:Double(box[2])*scale,height:Double(box[3])*scale))
            let bytes = ctx.data!.assumingMemoryBound(to:UInt8.self)
            for j in stride(from:0,to:640*360*4,by:4) {
                let a = Double(bytes[j+3])
                let factor = min(1,max(0,(a-90)/125))*255/max(1,a)
                for k in 0...3 { bytes[j+k] = UInt8(min(255,Double(bytes[j+k])*factor)) }
            }
            frames[id] = ctx.makeImage()!
        }
        cut(19,lift,[416,0,421,385],632,366,0.95)
        cut(20,lift,[838,0,416,385],1048,366,0.95)
        cut(21,lift,[0,386,416,409],216,780,0.88)
        cut(22,lift,[418,386,415,409],635,793,0.85)
        cut(23,lift,[835,386,419,409],1050,786,0.86)
        for i in 0...2 { cut(24+i,lift,[418*i,800,418,454],216+418*i,1243,0.79) }
        cut(30,jump,[0,0,512,510],260,487,0.73)
        cut(31,jump,[512,0,512,510],770,370,0.90)
        cut(32,jump,[1024,0,512,510],1274,445,0.91)
        cut(33,jump,[0,512,512,512],257,960,0.92)
        cut(34,jump,[512,512,512,512],750,955,0.90)
        cut(35,jump,[1024,512,512,512],1270,956,0.84)
        for (id,cg) in frames {
            try NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:])!.write(to:folder.appendingPathComponent("\(id).png"))
        }
        let route = Clips.hold
        let gif = CGImageDestinationCreateWithURL(URL(fileURLWithPath:"Assets/carry.gif") as CFURL,UTType.gif.identifier as CFString,route.count,nil)!
        CGImageDestinationSetProperties(gif,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
        for (id,delay) in route {
            CGImageDestinationAddImage(gif,frames[id]!,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:delay]] as CFDictionary)
        }
        precondition(CGImageDestinationFinalize(gif))
    }
}
