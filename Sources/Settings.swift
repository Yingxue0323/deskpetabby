import SwiftUI

class Controls: ObservableObject {
    @Published var clock = Countdown()
    @Published var now = Date()
    @Published var visible = true
    @Published var sleeping = false
    var onFinish: () -> Void = {}
    func update() {
        now = Date()
        if clock.expired(now:now) { onFinish() }
    }
}
struct Settings: View {
    @ObservedObject var model: Controls
    @AppStorage("minutes") var minutes = 25
    var body: some View {
        let running = model.clock.deadline != nil
        let paused = model.clock.paused != nil
        let seconds = Int(ceil(max(0,model.clock.deadline?.timeIntervalSince(model.now) ?? model.clock.paused ?? Double(minutes*60))))
        VStack(spacing:16) {
            Text(String(format:"%02d:%02d",seconds/60,seconds%60))
                .font(.system(size:42,weight:.medium,design:.rounded)).monospacedDigit()
            Stepper("专注 \(minutes) 分钟",value:$minutes,in:1...180).disabled(running || paused)
            HStack {
                Button(running ? "暂停" : paused ? "继续" : "开始") {
                    model.update()
                    if running { model.clock.pause() }
                    else { model.clock.start(seconds:Double(minutes*60),now:model.now) }
                }.buttonStyle(.borderedProminent)
                Button("重置") { model.clock = Countdown() }
            }
            Divider()
            Toggle("显示桌宠",isOn:$model.visible).onChange(of:model.visible) { _, value in
                if value { resumePet(); petPanel.orderFrontRegardless() }
                else { petPanel.orderOut(nil); player.stop() }
            }
            Toggle("睡觉",isOn:$model.sleeping).onChange(of:model.sleeping) { _, value in
                resting = value ? "sleep" : "idle"
                if model.visible && pet.pose != "carry" && pet.pose != "land" && (value || pet.pose == "sleep") { resumePet() }
            }
            HStack {
                Button("预览巨大猫") { model.onFinish() }
                Button("退出") { NSApp.terminate(nil) }
            }
        }.toggleStyle(.switch).padding(20).frame(width:260)
    }
}
