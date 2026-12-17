import SwiftUI

@Observable
final class RoomViewModel {
    private let store = PourStore.shared
    private let router = TabRouter.shared

    var hostCard: HostCardViewModel?
    var practice: PracticeBowlViewModel?
    var privacy: PrivacyPolicyViewModel?
    var alert: AlertContent?

    var house: HouseState { store.house }

    var eyebrow: String {
        let host = house.hostName.trimmingCharacters(in: .whitespaces)
        return host.isEmpty ? "The host's room" : "\(host)'s room"
    }

    var scenes: [PourScene] { store.scenes }

    var tonightScene: PourScene? {
        house.tonightSceneID.flatMap(store.scene)
    }

    var tonightLine: String {
        guard let scene = tonightScene else {
            return "No scene is set for tonight. Launch opens on the bowl you poured last."
        }
        return "Launch opens on \(store.firstUnfinished(in: scene).title), the first bowl in \(scene.title) still short of three stars."
    }

    var bells: [SoundCue] { SoundCue.adjustable }

    var quietCount: Int { house.silentCues.count }

    var bellsLine: String {
        if house.isMuted { return "Every bell is hushed, the table pours in silence" }
        if quietCount == 0 { return "Every bell rings" }
        return quietCount == 1 ? "1 bell is hushed" : "\(quietCount) bells are hushed"
    }

    var harvestGoal: Int {
        max(1, ZestTuning.harvestStarGoal)
    }

    var harvestProgress: Double {
        min(1, Double(store.totalStars) / Double(harvestGoal))
    }

    var harvestLine: String {
        "\(min(store.totalStars, harvestGoal)) of \(harvestGoal) stars in the harvest"
    }

    var harvestHint: String {
        let left = harvestGoal - store.totalStars
        return left > 0 ? "\(left) to go" : "All gold"
    }

    var recentBowls: [String] {
        store.nights.prefix(max(0, ZestTuning.basketPreviewDepth)).map(\.layoutTitle)
    }

    var footerNote: String {
        ZestTuning.footer
    }

    var versionText: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "SatsumaEve \(short) (\(build))"
    }

    func isUnlocked(_ scene: PourScene) -> Bool { store.isUnlocked(scene) }

    func isRinging(_ cue: SoundCue) -> Bool { !house.silentCues.contains(cue) }

    func chooseTonight(_ scene: PourScene?) {
        if let scene, !store.isUnlocked(scene) {
            SoundBoard.shared.play(.remove)
            Haptics.warning()
            alert = AlertContent(
                title: "\(scene.title) is still wrapped",
                message: store.lockLine(scene),
                mood: .festive,
                actions: [AlertAction("All right", role: .quiet)]
            )
            return
        }
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateHouse { $0.tonightSceneID = scene?.id }
        }
    }

    func pourTonight() {
        guard let scene = tonightScene else { return }
        router.pour(store.firstUnfinished(in: scene).id)
    }

    func toggleMute() {
        let muting = !house.isMuted
        store.updateHouse { $0.isMuted = muting }
        if !muting { SoundBoard.shared.play(.unlock) }
    }

    func toggle(_ cue: SoundCue) {
        let ringing = isRinging(cue)
        store.updateHouse { house in
            if ringing {
                house.silentCues.append(cue)
            } else {
                house.silentCues.removeAll { $0 == cue }
            }
        }
        if !ringing { SoundBoard.shared.play(cue) }
    }

    func preview(_ cue: SoundCue) {
        Haptics.tap()
        SoundBoard.shared.preview(cue)
    }

    func chooseCloth(_ cloth: ClothStyle) {
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.updateHouse { $0.cloth = cloth }
        }
    }

    func openHostCard() {
        SoundBoard.shared.play(.tap)
        hostCard = HostCardViewModel()
    }

    func openPractice() {
        SoundBoard.shared.play(.tap)
        practice = PracticeBowlViewModel()
    }

    func openPrivacy() {
        SoundBoard.shared.play(.tap)
        privacy = PrivacyPolicyViewModel()
    }

    func noteRate() {
        SoundBoard.shared.play(.tap)
        Haptics.tap()
    }
}
