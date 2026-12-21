import AppKit

private var uptime: Double { ProcessInfo.processInfo.systemUptime }

final class Pet: NSImageView {
    private(set) var pose = "idle"
    private var mirrored = false
    private var changed = 0.0
    private var hearts = -10.0
    private var next = uptime + 12
    private var until = 0.0
    private var last = uptime
    var pointerLocation: () -> NSPoint = { NSEvent.mouseLocation }
    private var pointer: NSPoint { pointerLocation() }
    private var pressed = false
    private var pressTime = 0.0
    private var start = NSPoint.zero
    private var origin = NSPoint.zero
    private var touch = false
    private var nearby = false
    private var pendingGreeting = false
    private var menuOpen = false
    private var liftedAt = 0.0
    private var lift: CGFloat = 0
    private let motion = Motion()
    private var landingStart = NSPoint.zero
    private var flightStart = 0.0
    private var flightDelay = 0.0

    func transition(_ name:String, left:Bool = false, seconds:Double = 0) {
        let now = uptime
        changed = now
        pose = name
        until = now + seconds
        if name != "sleep" { mirrored = left }
        motion.cancel()
        player.freeze()
        hearts = name == "love" ? now : -10
        if name == "idle" { next = now + .random(in:9...23) }
        switch name {
        case "carry":
            motion.begin(Clips.lift,at:now,loop:true)
        case "land":
            var route = Clips.jump
            route[0].1 += flightDelay
            motion.begin(route,at:now) {
                petPanel.setFrameOrigin(self.origin)
                resumePet()
            }
        default:
            playOriginal(name)
        }
        needsDisplay = true
    }
    private func playOriginal(_ name:String) {
        if name == "love" {
            player.play("small/idle",sequence:AnimationPlayer.affection,completion:resumePet)
        } else {
            player.play("small/"+name,completion:name == "click" ? resumePet : nil)
        }
    }
    override func draw(_ dirtyRect:NSRect) {
        let t = uptime
        NSGraphicsContext.saveGraphicsState()
        if mirrored, let ctx = NSGraphicsContext.current?.cgContext {
            ctx.translateBy(x:bounds.width,y:0)
            ctx.scaleBy(x:-1,y:1)
        }
        NSGraphicsContext.current?.imageInterpolation = .high
        image?.draw(in:bounds,from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
        NSGraphicsContext.restoreGraphicsState()
        for i in 0..<3 {
            let phase = (t-hearts-Double(i)*0.29)/1.12
            guard phase >= 0 && phase < 1 else { continue }
            let color = NSColor.systemPink.withAlphaComponent(sin(.pi*phase))
            let x = 128 + (i == 1 ? -1.0 : 1.0)*(31+phase*22+Double(i)*8)
            let y = 78+phase*45
            ("♥" as NSString).draw(at:NSPoint(x:x,y:isFlipped ? bounds.height-y-20 : y),
                withAttributes:[.foregroundColor:color,.font:NSFont.systemFont(ofSize:18+phase*6,weight:.bold)])
        }
    }
    override func acceptsFirstMouse(for event:NSEvent?) -> Bool { true }
    override func mouseDown(with event:NSEvent) {
        guard pose != "land" else { return }
        start = pointer
        origin = petPanel.frame.origin
        pressTime = uptime
        pressed = true
        let point = petPanel.convertPoint(fromScreen:pointer)
        let x = mirrored ? bounds.width-point.x : point.x
        switch pose {
        case "walk": touch = x > 135 && point.y > 41
        case "sleep": touch = x > 130
        default: touch = point.y > 52 && abs(x-128)<47
        }
    }
    private func carry() {
        if pose != "carry" { liftedAt = uptime; transition("carry") }
        let point = pointer
        let area = NSScreen.screens.first { $0.frame.contains(point) }?.visibleFrame ?? .zero
        let baseline = origin.y+point.y-start.y
        let height = max(32,area.minY+118-baseline)
        lift = height * min(1,(uptime-liftedAt)*4)
        petPanel.setFrameOrigin(NSPoint(x:origin.x+point.x-start.x,y:origin.y+point.y-start.y+lift))
    }
    override func mouseDragged(with event:NSEvent) {
        let p = pointer
        if pressed && (pose == "carry" || hypot(p.x-start.x,p.y-start.y)>4) { carry() }
    }
    override func mouseUp(with event:NSEvent) {
        guard pressed else { return }
        pressed = false
        if pose == "carry" {
            carry()
            landingStart = petPanel.frame.origin
            var target = landingStart
            target.y -= 118
            if let screen = NSScreen.screens.first(where: { $0.frame.contains(pointer) }) ?? NSScreen.main {
                let area = screen.visibleFrame
                target.x = max(area.minX,min(area.maxX-bounds.width,target.x))
                target.y = max(area.minY,min(area.maxY-bounds.height,target.y))
            }
            origin = target
            flightStart = uptime
            flightDelay = max(0,0.23-(flightStart-liftedAt))
            UserDefaults.standard.set(NSStringFromPoint(target),forKey:"position")
            transition("land")
        } else { transition(touch ? "love" : "click") }
    }
    override func rightMouseDown(with event:NSEvent) {
        guard !pressed, pose != "land" else { return }
        menuOpen = true
        let menu = NSMenu()
        for (i,title) in ["坐好","向左走","向右走","抬爪","摸摸","小睡一会儿"].enumerated() {
            let item = menu.addItem(withTitle:title,action:#selector(choose(_:)),keyEquivalent:"")
            item.target = self
            item.tag = i
        }
        NSMenu.popUpContextMenu(menu,with:event,for:self)
        menuOpen = false
    }
    @objc private func choose(_ item:NSMenuItem) {
        controls.sleeping = false
        resting = "idle"
        performAction(item.tag)
    }
    private func performAction(_ tag:Int) {
        switch tag {
        case 1,2:
            var left = tag == 1
            if let area = petPanel.screen?.visibleFrame {
                if petPanel.frame.minX <= area.minX+3 { left = false }
                if petPanel.frame.maxX >= area.maxX-3 { left = true }
            }
            transition("walk",left:left,seconds:.random(in:3...6))
        case 3: transition("click")
        case 4: transition("love")
        case 5: transition("sleep",seconds:.random(in:7...15))
        default: transition("idle")
        }
    }
    func update() {
        let t = uptime
        let dt = min(0.05,t-last)
        last = t
        motion.tick(t)
        if t-hearts < 1.8 { needsDisplay = true }
        guard !menuOpen else { return }
        if pressed {
            if t-pressTime >= 0.32 { carry() }
            return
        }
        let point = petPanel.convertPoint(fromScreen:pointer)
        let hit = NSPoint(x:mirrored ? bounds.width-point.x : point.x,y:point.y)
        if NSEvent.pressedMouseButtons == 0 { petPanel.ignoresMouseEvents = !player.hit(hit) }
        let distance = hypot(point.x-124,point.y-111)
        if distance >= 174 {
            nearby = false
            pendingGreeting = false
        } else if !nearby && distance < 160 {
            nearby = true
            pendingGreeting = pose == "idle" || pose == "click"
        }
        if pose == "land" {
            let p = min(1,max(0,(t-flightStart-flightDelay)/0.45))
            let x = landingStart.x + (origin.x-landingStart.x)*p
            let boost = max(0,118-(landingStart.y-origin.y))
            let rise = min(1,max(0,(t-flightStart)/max(0.001,flightDelay)))
            let y = landingStart.y + boost*rise - (landingStart.y+boost-origin.y)*p*p + 14*sin(.pi*p)
            petPanel.setFrameOrigin(NSPoint(x:x,y:y))
            return
        }
        if pose == "walk" {
            guard t < until, let area = petPanel.screen?.visibleFrame else { resumePet(); return }
            var pos = petPanel.frame.origin
            let ramp = max(0,min(1,(t-changed)*4,(until-t)*4))
            pos.x += (mirrored ? -1 : 1)*dt*54*ramp
            if pos.x < area.minX || pos.x+bounds.width > area.maxX { resumePet(); return }
            petPanel.setFrameOrigin(pos)
            return
        }
        if until > changed && t >= until && pose == "sleep" {
            resumePet()
            return
        }
        guard pose == "idle" else { return }
        if pendingGreeting {
            pendingGreeting = false
            transition("click")
        } else if !nearby && t >= next {
            performAction(Int.random(in:1...5))
        }
    }
}
