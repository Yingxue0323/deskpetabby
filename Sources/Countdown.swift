import Foundation
struct Countdown {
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
