import AppKit
import UniformTypeIdentifiers

// Deterministic playback of the same routes used in the live view.
func previewMotion() {
    let motion = Motion()
    let path = URL(fileURLWithPath:"build/carry-preview.gif")
    let routes:[([Clips.Step],Double)] = [
        (Clips.lift+Clips.hold,2.4),(Clips.jump,1.04)]
    let count = routes.reduce(0) { $0+Int(($1.1*25).rounded()) }
    let gif = CGImageDestinationCreateWithURL(path as CFURL,UTType.gif.identifier as CFString,count,nil)!
    CGImageDestinationSetProperties(gif,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
    player.freeze()
    for (i,route) in routes.enumerated() {
        motion.begin(route.0,at:1)
        for n in 0..<Int((route.1*25).rounded()) {
            let t = Double(n)/25
            motion.tick(1+t)
            let ctx = CGContext(data:nil,width:256,height:306,bitsPerComponent:8,bytesPerRow:1024,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            ctx.setFillColor(CGColor(gray:0.93,alpha:1))
            ctx.fill(CGRect(x:0,y:0,width:256,height:306))
            let p = min(1,t/0.45)
            let height = i == 1 ? 118*(1-p*p)+14*sin(.pi*p) : i == 0 ? 86+32*min(1,t/0.25) : 0
            ctx.draw(pet.image!.cgImage(forProposedRect:nil,context:nil,hints:nil)!,in:CGRect(x:0,y:height+10,width:256,height:144))
            let cg = ctx.makeImage()!
            CGImageDestinationAddImage(gif,cg,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:0.04]] as CFDictionary)
            if [15,39].contains(n) {
                try! NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/test-\(i)-\(n).png"))
            }
        }
    }
    precondition(CGImageDestinationFinalize(gif))
    resumePet()
}

// Record the live view during the interaction test, including the heart overlay.
func recordInteraction() {
    let url = URL(fileURLWithPath:"build/motion-preview.gif")
    let gif = CGImageDestinationCreateWithURL(url as CFURL,UTType.gif.identifier as CFString,55,nil)!
    CGImageDestinationSetProperties(gif,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
    for i in 0..<55 {
        DispatchQueue.main.asyncAfter(deadline:.now()+Double(i)*0.1) {
            let rep = pet.bitmapImageRepForCachingDisplay(in:pet.bounds)!
            pet.cacheDisplay(in:pet.bounds,to:rep)
            CGImageDestinationAddImage(gif,rep.cgImage!,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:0.1]] as CFDictionary)
            if i == 8 || i == 30 {
                try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/check-\(i).png"))
            }
            if i == 54 { precondition(CGImageDestinationFinalize(gif)) }
        }
    }
}
