import AppKit
import AVFoundation

final class CinemaPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { giant.dismiss() }
}

final class Giant: NSObject {
    let window = CinemaPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    private let film = CALayer()
    private let close = NSButton()
    private let video = AVPlayer()
    private var output: AVPlayerItemVideoOutput?
    private var timer: Timer?
    private var endObserver: NSObjectProtocol?
    private var restFrames = [CGImage]()
    private var restIndex = 0
    private var direction = -1
    private var restStart = 0.0
    private(set) var resting = false
    private(set) var decoded = 0
    private let testing = CommandLine.arguments.contains("--smoke-test")

    override init() {
        super.init()
        configure(window)
        window.level = .popUpMenu
        window.contentView?.wantsLayer = true
        window.contentView?.layer?.masksToBounds = true
        film.contentsGravity = .resize
        film.actions = ["contents":NSNull(),"bounds":NSNull(),"position":NSNull()]
        video.isMuted = true
        video.actionAtItemEnd = .pause
        window.contentView?.layer?.addSublayer(film)
        close.title = "关闭  ×"
        close.keyEquivalent = "\u{1b}"
        close.target = self
        close.action = #selector(dismiss)
        window.contentView?.addSubview(close)
    }

    @objc func dismiss() {
        timer?.invalidate()
        timer = nil
        window.orderOut(nil)
        video.pause()
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = nil
        video.replaceCurrentItem(with:nil)
        output = nil
        film.contents = nil
        restFrames.removeAll()
        resting = false
        decoded = 0
    }

    func show() {
        dismiss()
        pop.performClose(nil)
        guard let screen = petPanel.screen ?? NSScreen.main else { return }
        let bounds = testing ? NSRect(x:screen.visibleFrame.minX+20,y:screen.visibleFrame.minY+20,width:320,height:180) : screen.frame
        window.setFrame(bounds,display:true)
        close.frame = NSRect(x:bounds.width-112,y:(testing ? bounds.height : screen.visibleFrame.maxY-screen.frame.minY)-48,width:96,height:36)
        let item = AVPlayerItem(url:assets.appendingPathComponent("giant/2nd.mp4"))
        let stream = AVPlayerItemVideoOutput(pixelBufferAttributes:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA])
        item.add(stream)
        output = stream
        endObserver = NotificationCenter.default.addObserver(forName:AVPlayerItem.didPlayToEndTimeNotification,object:item,queue:.main) { [weak self] _ in
            guard let self, self.restFrames.count > 1 else { return }
            self.resting = true
            self.restIndex = self.restFrames.count-1
            self.direction = -1
            self.restStart = CACurrentMediaTime()
        }
        video.replaceCurrentItem(with:item)
        window.ignoresMouseEvents = true
        if !testing { window.makeKeyAndOrderFront(nil) }
        window.orderFrontRegardless()
        video.play()
        timer = Timer.scheduledTimer(withTimeInterval:1.0/60,repeats:true) { [weak self] _ in self?.render() }
        RunLoop.main.add(timer!,forMode:.common)
    }

    private func render() {
        if NSEvent.pressedMouseButtons == 0 {
            window.ignoresMouseEvents = !close.frame.contains(window.mouseLocationOutsideOfEventStream)
        }
        if resting {
            guard CACurrentMediaTime()-restStart >= 1.0/24 else { return }
            restStart += 1.0/24
            restIndex += direction
            if restIndex == 0 || restIndex == restFrames.count-1 { direction *= -1 }
            film.contents = restFrames[restIndex]
            return
        }
        guard let output else { return }
        let time = output.itemTime(forHostTime:CACurrentMediaTime())
        guard output.hasNewPixelBuffer(forItemTime:time),
              let buffer = output.copyPixelBuffer(forItemTime:time,itemTimeForDisplay:nil),
              let frame = Self.key(buffer) else { return }
        let size = window.frame.size
        let p = max(0,min(1,(time.seconds-3)/3))
        let width = min(size.width*(1+0.18*p*p*(3-2*p)),size.height*2.48)
        let height = width*480/848
        film.frame = NSRect(x:(size.width-width)/2,y:(size.height-height)/2,width:width,height:height)
        film.contents = frame
        decoded += 1
        if time.seconds >= 7.5 { restFrames.append(frame) }
        if testing && [26,72,165,210].contains(decoded) {
            try? NSBitmapImageRep(cgImage:frame).representation(using:.png,properties:[:])?.write(to:URL(fileURLWithPath:"build/giant-\(decoded).png"))
        }
    }

    // Key in straight BGRA and write premultiplied RGBA. Suppress green spill at fur edges.
    static func key(_ buffer:CVPixelBuffer) -> CGImage? {
        CVPixelBufferLockBaseAddress(buffer,.readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer,.readOnly) }
        let w = CVPixelBufferGetWidth(buffer), h = CVPixelBufferGetHeight(buffer)
        let stride = CVPixelBufferGetBytesPerRow(buffer)
        guard let src = CVPixelBufferGetBaseAddress(buffer),
              let ctx = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue),
              let dst = ctx.data?.assumingMemoryBound(to:UInt8.self) else { return nil }
        for y in 0..<h {
            let row = src.advanced(by:y*stride).assumingMemoryBound(to:UInt8.self)
            for x in 0..<w {
                let j = 4*x, k = 4*y*w+j
                let b = Int(row[j]), g = Int(row[j+1]), r = Int(row[j+2])
                let spill = g-max(r,b)
                let a = min(255,max(0,(38-spill)*9))
                if a == 0 { continue }
                dst[k] = UInt8(r*a/255)
                dst[k+1] = UInt8(min(g,(r*2+b)/3+2)*a/255)
                dst[k+2] = UInt8(b*a/255)
                dst[k+3] = UInt8(a)
            }
        }
        return ctx.makeImage()
    }
}
