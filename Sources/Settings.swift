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
    @State private var draft: String?
    @FocusState private var editingMinutes: Bool

    private var minuteText: Binding<String> {
        Binding(get: { draft ?? String(minutes) }, set: { text in
            draft = text
            if let value = Countdown.parseMinutes(text) { minutes = value }
        })
    }

    var body: some View {
        let invalid = draft.map { Countdown.parseMinutes($0) == nil } ?? false
        let running = model.clock.deadline != nil
        let paused = model.clock.paused != nil
        let seconds = Int(ceil(max(0,model.clock.deadline?.timeIntervalSince(model.now) ?? model.clock.paused ?? Double(minutes*60))))
        VStack(spacing:16) {
            Text(String(format:"%02d:%02d",seconds/60,seconds%60))
                .font(.system(size:42,weight:.medium,design:.rounded)).monospacedDigit()
            VStack(spacing: 4) {
                HStack {
                    Text("专注")
                    Spacer()
                    TextField("1–180", text: minuteText)
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.center)
                        .monospacedDigit()
                        .frame(width: 68)
                        .accessibilityLabel("专注分钟数")
                        .focused($editingMinutes)
                        .onSubmit {
                            if !invalid { draft = nil; editingMinutes = false }
                        }
                    Text("分钟")
                    Stepper("调整分钟数", value: Binding(
                        get: { minutes },
                        set: { minutes = $0; draft = nil }
                    ), in: Countdown.minuteRange).labelsHidden()
                }
                if invalid {
                    Text("请输入 1–180 之间的整数").font(.caption).foregroundStyle(.red)
                }
            }
            .disabled(running || paused)
            .onDisappear { draft = nil }
            HStack {
                Button(running ? "暂停" : paused ? "继续" : "开始") {
                    editingMinutes = false
                    draft = nil
                    model.update()
                    if running { model.clock.pause() }
                    else { model.clock.start(seconds:Double(minutes*60),now:model.now) }
                }.buttonStyle(.borderedProminent)
                    .disabled(invalid)
                Button("重置") { draft = nil; model.clock = Countdown() }
            }
            Divider()
            Toggle("显示桌宠",isOn:$model.visible).onChange(of:model.visible) { _, value in
                if value { ensurePetVisible(); resumePet(); petPanel.orderFrontRegardless() }
                else { petPanel.orderOut(nil); player.stop() }
            }
            Toggle("睡觉",isOn:$model.sleeping).onChange(of:model.sleeping) { _, value in
                resting = value ? "sleep" : "idle"
                if model.visible && pet.pose != "carry" && pet.pose != "land" && (value || pet.pose == "sleep") { resumePet() }
            }
            Button("找回小猫") {
                ensurePetVisible(center:true)
                model.visible = true
                resumePet()
                petPanel.orderFrontRegardless()
            }
            HStack {
                Button("预览巨大猫") { model.onFinish() }
                Button("退出") { NSApp.terminate(nil) }
            }
        }.toggleStyle(.switch).padding(20).frame(width:260)
    }
}
