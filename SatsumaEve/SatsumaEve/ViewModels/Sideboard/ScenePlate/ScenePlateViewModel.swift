import SwiftUI

@Observable
final class ScenePlateViewModel {
    private let store = PourStore.shared

    let scene: PourScene

    init(scene: PourScene) {
        self.scene = scene
    }

    var isUnlocked: Bool { store.isUnlocked(scene) }

    var lockLine: String { store.lockLine(scene) }

    var isPinned: Bool { store.house.pinnedSceneID == scene.id }

    var isTonight: Bool { store.house.tonightSceneID == scene.id }

    var starsLine: String { "\(store.stars(in: scene))/\(scene.layouts.count * 3)" }

    var attempts: Int { scene.layouts.reduce(0) { $0 + store.record($1.id).attempts } }

    var seals: Int { scene.layouts.reduce(0) { $0 + store.record($1.id).seals } }

    var progress: Double {
        Double(store.stars(in: scene)) / Double(max(1, scene.layouts.count * 3))
    }

    var firstUnfinished: BowlLayout { store.firstUnfinished(in: scene) }

    var isComplete: Bool {
        scene.layouts.allSatisfy { store.record($0.id).bestStars == 3 }
    }

    var pourTitle: String {
        isComplete ? "Pour \(scene.layouts[0].title) again" : "Pour \(firstUnfinished.title)"
    }

    var nightsKept: Int {
        let ids = Set(scene.layouts.map(\.id))
        return store.nights.filter { ids.contains($0.layoutID) }.count
    }

    func stars(_ layout: BowlLayout) -> Int { store.record(layout.id).bestStars }

    func detail(_ layout: BowlLayout) -> String {
        let record = store.record(layout.id)
        guard let seconds = record.bestSecondsLeft else {
            return record.attempts == 0 ? "Not poured yet" : "No seal in \(record.attempts == 1 ? "1 attempt" : "\(record.attempts) attempts")"
        }
        let spills = record.fewestSpills ?? 0
        return "Best seal with \(seconds)s left and \(spills == 1 ? "1 spill" : "\(spills) spills")"
    }

    func togglePin() {
        let pinned = isPinned
        SoundBoard.shared.play(pinned ? .remove : .save)
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateHouse { $0.pinnedSceneID = pinned ? nil : scene.id }
        }
    }

    func toggleTonight() {
        let tonight = isTonight
        SoundBoard.shared.play(tonight ? .remove : .toggle)
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateHouse { $0.tonightSceneID = tonight ? nil : scene.id }
        }
    }
}
