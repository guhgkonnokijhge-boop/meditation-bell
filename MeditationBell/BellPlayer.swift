import AVFoundation
import UIKit

/// Plays bell sounds reliably, including with the screen locked.
/// The old category leader's #1 complaint was "the bell doesn't ring",
/// so: .playback audio session (ignores silent switch, works in
/// background with UIBackgroundModes=audio) + preloaded players.
final class BellPlayer {
    static let shared = BellPlayer()
    private var players: [BellSound: AVAudioPlayer] = [:]
    var volume: Float = 0.8 {
        didSet { players.values.forEach { $0.volume = volume } }
    }

    private init() {
        configureSession()
        for sound in BellSound.allCases {
            if let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "wav"),
               let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                player.volume = volume
                players[sound] = player
            }
        }
    }

    private func configureSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Non-fatal: bells still play in foreground.
        }
    }

    func ring(_ sound: BellSound, vibrate: Bool) {
        configureSession()
        if let player = players[sound] {
            player.currentTime = 0
            player.volume = volume
            player.play()
        }
        if vibrate {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
}
