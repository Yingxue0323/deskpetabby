import Foundation
struct Countdown {
    static let minuteRange = 1...180

    static func parseMinutes(_ input: String) -> Int? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
            .applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? input
        guard text.allSatisfy({ $0.isNumber }), let value = Int(text),
              minuteRange.contains(value) else { return nil }
        return value
    }

    var deadline: Date?
    var paused: TimeInterval?
    mutating func start(seconds: TimeInterval, now: Date = Date()) {
        deadline = now.addingTimeInterval(paused ?? seconds)
        paused = nil
    }
    mutating func pause(now: Date = Date()) {
        guard let deadline, deadline > now else { return }
        paused = deadline.timeIntervalSince(now)
        self.deadline = nil
    }
    mutating func expired(now: Date = Date()) -> Bool {
        guard let deadline, deadline <= now else { return false }
        self.deadline = nil
        return true
    }
}
