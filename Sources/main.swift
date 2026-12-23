import AppKit
let app = NSApplication.shared
let petPanel = NSPanel(contentRect: NSRect(x: 100,y: 100,width: 180,height: 180), styleMask: [.borderless,.nonactivatingPanel], backing: .buffered, defer: false)
let assets = Bundle.main.resourceURL!.appendingPathComponent("Assets")
let pet = Pet()
func configure(_ window: NSPanel) {
    window.backgroundColor = .clear
    window.isOpaque = false
    window.hasShadow = false
    window.level = .floating
    window.hidesOnDeactivate = false
    window.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary]
}
configure(petPanel)
petPanel.setContentSize(NSSize(width:256,height:144))
func ensurePetVisible(center: Bool = false) {
    let frame = petPanel.frame
    if !center && NSScreen.screens.contains(where: { $0.visibleFrame.contains(frame) }) { return }
    let pointerScreen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) }
    guard let screen = pointerScreen ?? NSScreen.main else { return }
    let area = screen.visibleFrame
    let point = NSPoint(x:floor(area.midX-frame.width/2), y:floor(area.midY-frame.height/2))
    petPanel.setFrameOrigin(point)
    UserDefaults.standard.set(NSStringFromPoint(point), forKey:"position")
}
if let saved = UserDefaults.standard.string(forKey:"position") {
    petPanel.setFrameOrigin(NSPointFromString(saved))
}
ensurePetVisible()
let displayObserver = NotificationCenter.default.addObserver(
    forName: NSApplication.didChangeScreenParametersNotification, object:nil, queue:.main
) { _ in ensurePetVisible() }
petPanel.contentView = pet
pet.imageScaling = .scaleProportionallyUpOrDown
let player = AnimationPlayer(pet)
var resting = "idle"
func resumePet() { pet.transition(resting) }
resumePet()
petPanel.orderFrontRegardless()
let pointerTimer = Timer.scheduledTimer(withTimeInterval:1.0/60,repeats:true) { _ in
    if petPanel.isVisible { pet.update() }
}
import SwiftUI
let controls = Controls()
let item = NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
let pop = NSPopover()
pop.behavior = .transient
pop.contentViewController = NSHostingController(rootView:Settings(model:controls))
class MenuTarget: NSObject {
    @objc func toggle(_ sender:NSStatusBarButton) {
        if pop.isShown { pop.performClose(nil) }
        else { pop.show(relativeTo:sender.bounds,of:sender,preferredEdge:.minY) }
    }
}
let target = MenuTarget()
item.button?.image = NSImage(systemSymbolName:"pawprint.fill",accessibilityDescription:"DeskPet")
item.button?.target = target
item.button?.action = #selector(MenuTarget.toggle)
let tick = Timer.scheduledTimer(withTimeInterval:0.5,repeats:true) { _ in
    if controls.clock.deadline != nil { controls.update() }
}
RunLoop.main.add(tick,forMode:.common)
let wake = NSWorkspace.shared.notificationCenter.addObserver(forName:NSWorkspace.didWakeNotification,object:nil,queue:.main) { _ in controls.update() }
let giant = Giant()
controls.onFinish = { giant.show() }
if CommandLine.arguments.contains("--smoke-test") {
    DispatchQueue.main.async {
        precondition(player.hit(NSPoint(x:128,y:72)))
        precondition(!player.hit(NSPoint(x:1,y:1)))
        previewMotion()
        let event = NSEvent.mouseEvent(with:.leftMouseDown,location:.zero,modifierFlags:[],timestamp:0,windowNumber:petPanel.windowNumber,context:nil,eventNumber:1,clickCount:1,pressure:1)!
        let original = UserDefaults.standard.object(forKey:"position")
        petPanel.center()
        let fixedPointer = NSPoint(x:petPanel.frame.midX,y:petPanel.frame.midY)
        pet.pointerLocation = { fixedPointer }
        pet.mouseDown(with:event)
        DispatchQueue.main.asyncAfter(deadline:.now()+1.04) {
            precondition(pet.pose == "carry")
            let top = petPanel.frame.minY
            pet.mouseUp(with:event)
            UserDefaults.standard.set(original,forKey:"position")
            precondition(pet.pose == "land")
            DispatchQueue.main.asyncAfter(deadline:.now()+0.6) {
                precondition(abs(top-petPanel.frame.minY-118) < 2)
            }
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+2.22) {
            precondition(pet.pose == "idle")
            pet.transition("love")
            recordInteraction()
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+4.6) {
            precondition(pet.pose == "idle")
            pet.pointerLocation = { NSPoint(x:fixedPointer.x+400,y:fixedPointer.y) }
            pet.update()
            pet.pointerLocation = { fixedPointer }
            pet.update()
            precondition(pet.pose == "click")
            precondition(pet.image?.representations.first?.pixelsWide == 640)
        }
        controls.clock.start(seconds:0)
        controls.update()
        precondition(giant.window.isVisible)
        DispatchQueue.main.asyncAfter(deadline:.now()+8.4) {
            precondition(pet.pose == "idle")
            pet.update()
            precondition(pet.pose == "idle")
            pet.pointerLocation = { NSPoint(x:fixedPointer.x+400,y:fixedPointer.y) }
            pet.update()
            pet.pointerLocation = { fixedPointer }
            pet.update()
            precondition(pet.pose == "click")
            pet.transition("sleep")
            let first = try! Data(contentsOf:assets.appendingPathComponent("small/sleep/0.png"))
            precondition((pet.image?.representations.first as? NSBitmapImageRep)?.tiffRepresentation == NSBitmapImageRep(data:first)?.tiffRepresentation)
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+11.5) {
            precondition(pet.pose == "sleep" && pet.image?.representations.first?.pixelsWide == 640)
            print("Keyed frames",giant.decoded,"resting",giant.resting)
            precondition(giant.resting && giant.decoded > 150)
            giant.dismiss()
            precondition(!giant.window.isVisible)
            print("DeskPet OK")
            app.terminate(nil)
        }
    }
}
app.run()
