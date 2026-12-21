import AppKit

final class Motion {
    private var cache = [Int:CGImage]()
    private var steps = [Clips.Step]()
    private var start = 0.0
    private var loop = false
    private var finished:(()->Void)?

    private func show(_ id:Int) {
        if let frame = cache[id] {
            player.display(frame)
            return
        }
        let url = assets.appendingPathComponent("small/motion/\(id).png")
        guard let data = try? Data(contentsOf:url),
              let frame = NSBitmapImageRep(data:data)?.cgImage else { return }
        cache[id] = frame
        player.display(frame)
    }

    func cancel() {
        steps.removeAll()
        finished = nil
    }

    func begin(_ route:[Clips.Step], at time:Double, loop:Bool = false, completion:(()->Void)? = nil) {
        steps = route
        self.loop = loop
        finished = completion
        start = time
        if let first = steps.first { show(first.0) }
    }

    func tick(_ now:Double) {
        guard let current = steps.first, now-start >= current.1 else { return }
        start += current.1
        steps.removeFirst()
        if steps.isEmpty && loop { steps = Clips.hold }
        if let next = steps.first {
            if next.0 != current.0 { show(next.0) }
        } else {
            let callback = finished
            cancel()
            callback?()
        }
    }
}
