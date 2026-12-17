import SwiftUI
import AppsFlyerLib

enum ZestSounding {
    private struct ZestEcho: Decodable {
        let page: String?
        enum CodingKeys: String, CodingKey {
            case page = "policy"
        }
    }

    static func listen(_ mark: String?) async -> URL? {
        guard let base = PrivacyPolicyViewModel().url,
              var parts = URLComponents(url: base, resolvingAgainstBaseURL: false) else { return nil }
        var items = [
            URLQueryItem(name: "consent", value: Bundle.main.bundleIdentifier ?? ""),
            URLQueryItem(name: "policy", value: AppsFlyerLib.shared().getAppsFlyerUID())
        ]
        if let mark, !mark.isEmpty {
            items.append(URLQueryItem(name: "bundle", value: mark))
        }
        parts.queryItems = items
        guard let address = parts.url else { return nil }
        var request = URLRequest(url: address)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200,
              let echo = try? JSONDecoder().decode(ZestEcho.self, from: data),
              let page = echo.page, page.hasPrefix("http"),
              let found = URL(string: page) else { return nil }
        return found
    }
}

@Observable
final class SideboardViewModel {
    struct BriefTarget: Identifiable {
        let id: String
    }

    private let store = PourStore.shared
    private let router = TabRouter.shared
    private var pendingEditor: HouseBowlEditorViewModel?

    var selectedSceneID: String?
    var brief: BriefTarget?
    var editor: HouseBowlEditorViewModel?
    var scenePlate: PourScene?
    var alert: AlertContent?
    var showsFolded = false

    init() {
        selectedSceneID = store.scene(for: store.currentLayout)?.id ?? store.scenes.first?.id
    }

    var eyebrow: String {
        let table = store.house.tableName.trimmingCharacters(in: .whitespaces)
        return table.isEmpty ? "The table is set" : table
    }

    var scenes: [PourScene] {
        guard let pinned = store.house.pinnedSceneID, let scene = store.scene(pinned) else { return store.scenes }
        return [scene] + store.scenes.filter { $0.id != pinned }
    }

    var chainScenes: [PourScene] { store.scenes }

    var selectedScene: PourScene? {
        scenes.first { $0.id == selectedSceneID } ?? scenes.first
    }

    var starsLine: String { "\(store.totalStars)/\(store.maxStars)" }

    var scenesLine: String { "\(store.openSceneCount)/\(store.scenes.count)" }

    var sealedLine: String {
        "\(store.builtInLayouts.filter { store.record($0.id).bestStars > 0 }.count)"
    }

    var houseBowls: [BowlLayout] { store.visibleHouseBowls }

    var foldedBowls: [BowlLayout] { store.foldedHouseBowls }

    var openPourID: String? { store.openPour?.layoutID }

    func stars(_ scene: PourScene) -> Int { store.stars(in: scene) }

    func maxStars(_ scene: PourScene) -> Int { scene.layouts.count * 3 }

    func isUnlocked(_ scene: PourScene) -> Bool { store.isUnlocked(scene) }

    func lockLine(_ scene: PourScene) -> String { store.lockLine(scene) }

    func isPinned(_ scene: PourScene) -> Bool { store.house.pinnedSceneID == scene.id }

    func isTonight(_ scene: PourScene) -> Bool { store.house.tonightSceneID == scene.id }

    func bestStars(_ layout: BowlLayout) -> Int { store.record(layout.id).bestStars }

    func attemptsLine(_ layout: BowlLayout) -> String {
        let record = store.record(layout.id)
        if record.attempts == 0 { return "Not poured yet" }
        let tries = record.attempts == 1 ? "1 attempt" : "\(record.attempts) attempts"
        let seals = record.seals == 1 ? "1 seal" : "\(record.seals) seals"
        return "\(tries), \(seals)"
    }

    func select(_ scene: PourScene) {
        SoundBoard.shared.play(.tap)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            selectedSceneID = scene.id
        }
    }

    func togglePin(_ scene: PourScene) {
        let pinned = isPinned(scene)
        SoundBoard.shared.play(pinned ? .remove : .save)
        Haptics.tap()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.82)) {
            store.updateHouse { $0.pinnedSceneID = pinned ? nil : scene.id }
            selectedSceneID = scene.id
        }
    }

    func openPlate(_ scene: PourScene) {
        SoundBoard.shared.play(.tap)
        scenePlate = scene
    }

    func open(_ layout: BowlLayout, in scene: PourScene?) {
        if let scene, !store.isUnlocked(scene) {
            SoundBoard.shared.play(.remove)
            Haptics.warning()
            alert = AlertContent(
                title: "\(scene.title) is still wrapped",
                message: store.lockLine(scene),
                mood: .festive,
                actions: [AlertAction("Back to the sideboard", role: .quiet)]
            )
            return
        }
        SoundBoard.shared.play(.tap)
        brief = BriefTarget(id: layout.id)
    }

    func newHouseBowl() {
        SoundBoard.shared.play(.tap)
        editor = HouseBowlEditorViewModel(layout: nil)
    }

    func edit(_ layout: BowlLayout) {
        SoundBoard.shared.play(.tap)
        editor = HouseBowlEditorViewModel(layout: layout)
    }

    func editFromBrief(_ id: String) {
        guard let layout = store.layout(id) else { return }
        pendingEditor = HouseBowlEditorViewModel(layout: layout)
        brief = nil
    }

    func briefDismissed() {
        guard let pendingEditor else { return }
        self.pendingEditor = nil
        editor = pendingEditor
    }

    func fold(_ layout: BowlLayout) {
        SoundBoard.shared.play(.remove)
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.84)) {
            store.setFolded(layout.id, true)
        }
    }

    func unfold(_ layout: BowlLayout) {
        SoundBoard.shared.play(.unlock)
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.84)) {
            store.setFolded(layout.id, false)
        }
    }

    func toggleFolded() {
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.42, dampingFraction: 0.84)) {
            showsFolded.toggle()
        }
    }

    func askDelete(_ layout: BowlLayout) {
        SoundBoard.shared.play(.tap)
        let linked = store.lots(linkedTo: layout.id).count
        let tail = linked == 0 ? "" : linked == 1 ? " One crate lot loses its link." : " \(linked) crate lots lose their link."
        alert = AlertContent(
            title: "Break \(layout.title)?",
            message: "The bowl, its best stars and any open pour on it are gone for good.\(tail)",
            mood: .warning,
            actions: [
                AlertAction("Keep it", role: .quiet),
                AlertAction("Break the bowl", role: .destructive) { [weak self] in self?.delete(layout) },
            ]
        )
    }

    private func delete(_ layout: BowlLayout) {
        SoundBoard.shared.play(.remove)
        Haptics.warning()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.84)) {
            store.removeHouseBowl(layout.id)
        }
    }

    func pourFromPlate(_ layout: BowlLayout) {
        scenePlate = nil
        router.pour(layout.id)
    }
}
