import Foundation
import UIKit
import UserNotifications

/// Meditation session timer with interval bells.
///
/// Reliability design (the whole point of this app):
/// 1. In-app timer rings bells while running, foreground or background
///    (background audio mode keeps the process alive).
/// 2. Local notifications with the bell sound are scheduled for every
///    interval + the end as a backup, so even if iOS suspends the app,
///    the bell still rings on the lock screen.
/// 3. State is derived from wall-clock dates, not tick counting, so
///    returning from background shows the correct remaining time.
final class SessionEngine: ObservableObject {
    @Published var isRunning = false
    @Published var remainingSeconds: Int = 0
    @Published var elapsedSeconds: Int = 0

    private var timer: Timer?
    private var startDate: Date?
    private var endDate: Date?
    private var nextBellDate: Date?
    private var settings: Settings?

    struct Settings {
        var durationMinutes: Int
        var intervalMinutes: Int   // 0 = no interval bells
        var sound: BellSound
        var volume: Float
        var vibrate: Bool
        var startBell: Bool
        var endBell: Bool
        var keepScreenAwake: Bool
    }

    func start(settings: Settings) {
        stop(ringEndBell: false)
        self.settings = settings
        let now = Date()
        startDate = now
        endDate = now.addingTimeInterval(TimeInterval(settings.durationMinutes * 60))
        if settings.intervalMinutes > 0 {
            nextBellDate = now.addingTimeInterval(TimeInterval(settings.intervalMinutes * 60))
        } else {
            nextBellDate = nil
        }
        isRunning = true
        remainingSeconds = settings.durationMinutes * 60
        elapsedSeconds = 0

        BellPlayer.shared.volume = settings.volume
        if settings.startBell {
            BellPlayer.shared.ring(settings.sound, vibrate: settings.vibrate)
        }
        if settings.keepScreenAwake {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        scheduleBackupNotifications(settings: settings, from: now)
        startTimer()
    }

    func stop(ringEndBell: Bool) {
        timer?.invalidate()
        timer = nil
        isRunning = false
        UIApplication.shared.isIdleTimerDisabled = false
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        if ringEndBell, let settings = settings, settings.endBell {
            BellPlayer.shared.ring(settings.sound, vibrate: settings.vibrate)
        }
        settings = nil
        startDate = nil
        endDate = nil
        nextBellDate = nil
    }

    private func startTimer() {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        guard isRunning, let end = endDate, let start = startDate,
              let settings = settings else { return }
        let now = Date()
        remainingSeconds = max(0, Int(end.timeIntervalSince(now).rounded()))
        elapsedSeconds = max(0, Int(now.timeIntervalSince(start)))

        if let next = nextBellDate, now >= next, next < end {
            BellPlayer.shared.ring(settings.sound, vibrate: settings.vibrate)
            nextBellDate = next.addingTimeInterval(TimeInterval(settings.intervalMinutes * 60))
        }
        if now >= end {
            stop(ringEndBell: true)
            remainingSeconds = 0
        }
    }

    /// Backup bells via local notifications (lock-screen proof).
    private func scheduleBackupNotifications(settings: Settings, from start: Date) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            var fireDates: [Date] = []
            if settings.intervalMinutes > 0 {
                var t = settings.intervalMinutes * 60
                while t < settings.durationMinutes * 60 {
                    fireDates.append(start.addingTimeInterval(TimeInterval(t)))
                    t += settings.intervalMinutes * 60
                }
            }
            if settings.endBell {
                fireDates.append(start.addingTimeInterval(TimeInterval(settings.durationMinutes * 60)))
            }
            for (index, date) in fireDates.enumerated() {
                let content = UNMutableNotificationContent()
                content.title = "Meditation Bell"
                content.body = index == fireDates.count - 1 && settings.endBell
                    ? "Session complete." : "Interval bell."
                content.sound = UNNotificationSound(named: UNNotificationSoundName(settings.sound.fileName))
                let interval = date.timeIntervalSinceNow
                guard interval > 1 else { continue }
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
                let request = UNNotificationRequest(identifier: "bell-\(index)",
                                                    content: content, trigger: trigger)
                center.add(request)
            }
        }
    }
}
