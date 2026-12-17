import AVFoundation
import UIKit
import OneSignalFramework

enum ZestBell {
    private static var beacon: String? {
        guard let head = ZestLoom.plist("PeelBell").flatMap({ ZestLoom.read($0) }),
              let tail = ZestLoom.read("mbfjnbhaabvjvlxzhxhxhhmljjkfsjnzlhzk") else { return nil }
        return head + tail
    }

    static func open(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        guard let beacon, !beacon.isEmpty else { return }
        OneSignal.Debug.setLogLevel(.LL_NONE)
        OneSignal.initialize(beacon, withLaunchOptions: options)
    }

    static func bind(_ guest: String) {
        guard !guest.isEmpty else { return }
        OneSignal.login(guest)
    }

    static func ask() {
        OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: false)
    }
}

final class SoundBoard {
    static let shared = SoundBoard()

    private var players: [SoundCue: [AVAudioPlayer]] = [:]
    private var nextVoice: [SoundCue: Int] = [:]

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for cue in SoundCue.allCases {
            guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "m4a") else { continue }
            let voices = [.drop, .settle, .spill, .tick].contains(cue) ? 3 : 1
            players[cue] = (0..<voices).compactMap { _ in
                let player = try? AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
                return player
            }
        }
    }

    func play(_ cue: SoundCue) {
        guard PourStore.shared.allows(cue) else { return }
        preview(cue)
    }

    func preview(_ cue: SoundCue) {
        guard let voices = players[cue], !voices.isEmpty else { return }
        let index = (nextVoice[cue] ?? 0) % voices.count
        nextVoice[cue] = index + 1
        let player = voices[index]
        player.currentTime = 0
        player.volume = cue.volume
        player.play()
    }
}
