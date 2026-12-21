import AppKit

final class AnimationPlayer {
    let view: NSImageView
    private var timer: Timer?
    private let cache = NSCache<NSURL, NSBitmapImageRep>()
    private var bitmap: NSBitmapImageRep?
    init(_ view: NSImageView) {
        self.view = view
        cache.totalCostLimit = 40 * 1024 * 1024
    }
    func freeze() { timer?.invalidate(); timer = nil }
    func display(_ cg:CGImage) {
        bitmap = NSBitmapImageRep(cgImage:cg)
        view.image = NSImage(cgImage:cg,size:view.bounds.size)
    }
    func stop() {
        timer?.invalidate()
        timer = nil
        bitmap = nil
        view.image = nil
        cache.removeAllObjects()
    }
    func hit(_ point: NSPoint) -> Bool {
        guard let bitmap, view.bounds.contains(point) else { return false }
        let x = Int(point.x / view.bounds.width * CGFloat(bitmap.pixelsWide))
        let y = bitmap.pixelsHigh - 1 - Int(point.y / view.bounds.height * CGFloat(bitmap.pixelsHigh))
        return (bitmap.colorAt(x:x,y:y)?.alphaComponent ?? 0) > 0.15
    }
    // The original idle clip contains a full-body slow blink and bow.
    static let affection: [(Int, Double)] = [
        (9,0.10),(10,0.10),(11,0.12),(12,0.14),(13,0.19),(14,0.26),
        (15,0.28),(16,0.17),(17,0.13),(18,0.11),(19,0.10),(20,0.10)
    ]
    func play(_ path: String, sequence: [(Int,Double)]? = nil, completion: (() -> Void)? = nil) {
        timer?.invalidate()
        let folder = assets.appendingPathComponent(path)
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("times.json")),
              let delays = try? JSONDecoder().decode([Double].self,from:data),
              !delays.isEmpty else { completion?(); return }
        let frames = sequence ?? Array(delays.enumerated())
        guard !frames.isEmpty else { completion?(); return }
        func show(_ index: Int) {
            if index == frames.count, let completion { completion(); return }
            let (i, delay) = frames[index % frames.count]
            let url = folder.appendingPathComponent("\(i).png")
            guard let rep = cache.object(forKey:url as NSURL) ?? (try? Data(contentsOf:url)).flatMap({ NSBitmapImageRep(data:$0) }) else {
                completion?()
                return
            }
            cache.setObject(rep,forKey:url as NSURL,cost:rep.bytesPerRow * rep.pixelsHigh)
            bitmap = rep
            let image = NSImage(size:rep.size)
            image.addRepresentation(rep)
            view.image = image
            timer = Timer.scheduledTimer(withTimeInterval:max(0.01,delay), repeats:false) { _ in show(i+1) }
            RunLoop.main.add(timer!, forMode:.common)
        }
        show(0)
    }
}
