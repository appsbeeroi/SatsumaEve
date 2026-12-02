import Foundation
import Observation

@Observable
final class PourStore {
    static let shared = PourStore()

    private let storage = JSONStorage()

    let catalog: SceneCatalog
    private(set) var house: HouseState
    private(set) var progress: ProgressState
    private(set) var nightsFile: NightsFile
    private(set) var lots: [FruitLot]
    private(set) var houseBowls: [BowlLayout]

    private init() {
        catalog = JSONStorage.bundledCatalog()
        house = storage.load(HouseState.self, from: .house) ?? HouseState()
        progress = storage.load(ProgressState.self, from: .progress) ?? ProgressState()
        nightsFile = storage.load(NightsFile.self, from: .nights) ?? NightsFile()
        houseBowls = storage.load([BowlLayout].self, from: .bowls) ?? []
        var stored = storage.load([FruitLot].self, from: .lots) ?? []
        for lot in FruitLot.builtIn where !stored.contains(where: { $0.id == lot.id }) {
            stored.insert(lot, at: 0)
        }
        lots = stored
    }

    var scenes: [PourScene] { catalog.scenes }

    var nights: [KeptNight] { nightsFile.nights }

    var papers: [PaperTally] { nightsFile.papers }

    var openPour: OpenPour? { progress.openPour }

    var builtInLayouts: [BowlLayout] {
        scenes.flatMap(\.layouts)
    }

    var visibleHouseBowls: [BowlLayout] {
        houseBowls.filter { !$0.isFolded }
    }

    var foldedHouseBowls: [BowlLayout] {
        houseBowls.filter(\.isFolded)
    }

    var totalStars: Int {
        builtInLayouts.reduce(0) { $0 + record($1.id).bestStars }
    }

    var maxStars: Int {
        builtInLayouts.count * 3
    }

    var openSceneCount: Int {
        scenes.filter(isUnlocked).count
    }

    var currentLayout: BowlLayout {
        if let id = progress.currentLayoutID, let layout = layout(id) {
            return layout
        }
        if let id = house.tonightSceneID, let scene = scene(id), isUnlocked(scene) {
            return firstUnfinished(in: scene)
        }
        return scenes.first.map(firstUnfinished) ?? BowlLayout.draft(sleeve: Array(repeating: .satsuma, count: 8))
    }

    func allows(_ cue: SoundCue) -> Bool {
        !house.isMuted && !house.silentCues.contains(cue)
    }

    func layout(_ id: String) -> BowlLayout? {
        builtInLayouts.first { $0.id == id } ?? houseBowls.first { $0.id == id }
    }

    func scene(_ id: String) -> PourScene? {
        scenes.first { $0.id == id }
    }

    func scene(for layout: BowlLayout) -> PourScene? {
        layout.sceneID.flatMap(scene)
    }

    func sceneTitle(for layout: BowlLayout) -> String {
        scene(for: layout)?.title ?? "House bowls"
    }

    func record(_ id: String) -> LayoutRecord {
        progress.records[id] ?? LayoutRecord()
    }

    func stars(in scene: PourScene) -> Int {
        scene.layouts.reduce(0) { $0 + record($1.id).bestStars }
    }

    func isUnlocked(_ scene: PourScene) -> Bool {
        guard let index = scenes.firstIndex(of: scene), index > 0 else { return true }
        return scenes[index - 1].layouts.allSatisfy { record($0.id).bestStars > 0 }
    }

    func lockLine(_ scene: PourScene) -> String {
        guard let index = scenes.firstIndex(of: scene), index > 0 else { return "" }
        let previous = scenes[index - 1]
        let missing = previous.layouts.filter { record($0.id).bestStars == 0 }.count
        let tail = missing == 1 ? "1 bowl is still without a star." : "\(missing) bowls are still without a star."
        return "Earn at least one star on every \(previous.title) bowl to open \(scene.title). \(tail)"
    }

    func firstUnfinished(in scene: PourScene) -> BowlLayout {
        scene.layouts.first { record($0.id).bestStars < 3 } ?? scene.layouts[0]
    }

    func nextLayout(after layout: BowlLayout) -> BowlLayout? {
        if layout.isHouse {
            guard let index = visibleHouseBowls.firstIndex(where: { $0.id == layout.id }) else { return nil }
            return visibleHouseBowls.dropFirst(index + 1).first
        }
        guard let scene = scene(for: layout), let index = scene.layouts.firstIndex(of: layout) else { return nil }
        if index + 1 < scene.layouts.count {
            return scene.layouts[index + 1]
        }
        guard let sceneIndex = scenes.firstIndex(of: scene), sceneIndex + 1 < scenes.count else { return nil }
        let next = scenes[sceneIndex + 1]
        return isUnlocked(next) ? next.layouts.first : nil
    }

    func setCurrentLayout(_ id: String) {
        progress.currentLayoutID = id
        saveProgress()
    }

    func saveOpenPour(_ pour: OpenPour?) {
        progress.openPour = pour
        saveProgress()
    }

    @discardableResult
    func finishAttempt(layout: BowlLayout, outcome: PourOutcome, stars: Int, secondsLeft: Int, spilled: Int) -> PourScene? {
        let lockedBefore = scenes.filter { !isUnlocked($0) }
        var record = record(layout.id)
        record.attempts += 1
        if outcome == .sealed {
            record.seals += 1
            record.bestStars = max(record.bestStars, stars)
            record.bestSecondsLeft = max(record.bestSecondsLeft ?? 0, secondsLeft)
            record.fewestSpills = min(record.fewestSpills ?? spilled, spilled)
        }
        progress.records[layout.id] = record
        progress.openPour = nil
        saveProgress()
        return lockedBefore.first(where: isUnlocked)
    }

    func updateHouse(_ change: (inout HouseState) -> Void) {
        change(&house)
        storage.save(house, to: .house)
    }

    func addNight(_ night: KeptNight) {
        nightsFile.nights.insert(night, at: 0)
        saveNights()
    }

    func updateNight(_ night: KeptNight) {
        guard let index = nightsFile.nights.firstIndex(where: { $0.id == night.id }) else { return }
        nightsFile.nights[index] = night
        saveNights()
    }

    func night(_ id: UUID) -> KeptNight? {
        nightsFile.nights.first { $0.id == id }
    }

    func removeNight(_ id: UUID) {
        nightsFile.nights.removeAll { $0.id == id }
        for index in nightsFile.nights.indices where nightsFile.nights[index].compareID == id {
            nightsFile.nights[index].compareID = nil
        }
        saveNights()
    }

    var pinnedNights: [KeptNight] {
        nights.filter(\.isPinned).sorted { ($0.pinnedAt ?? .distantPast) < ($1.pinnedAt ?? .distantPast) }
    }

    func pin(_ id: UUID, replacing old: UUID? = nil) {
        if let old, let index = nightsFile.nights.firstIndex(where: { $0.id == old }) {
            nightsFile.nights[index].pinnedAt = nil
        }
        guard let index = nightsFile.nights.firstIndex(where: { $0.id == id }) else { return }
        nightsFile.nights[index].pinnedAt = .now
        saveNights()
    }

    func unpin(_ id: UUID) {
        guard let index = nightsFile.nights.firstIndex(where: { $0.id == id }) else { return }
        nightsFile.nights[index].pinnedAt = nil
        saveNights()
    }

    func savePaper(_ paper: PaperTally) {
        if let index = nightsFile.papers.firstIndex(where: { $0.id == paper.id }) {
            nightsFile.papers[index] = paper
        } else {
            nightsFile.papers.insert(paper, at: 0)
        }
        saveNights()
    }

    func removePaper(_ id: UUID) {
        nightsFile.papers.removeAll { $0.id == id }
        saveNights()
    }

    func saveLot(_ lot: FruitLot) {
        if let index = lots.firstIndex(where: { $0.id == lot.id }) {
            lots[index] = lot
        } else {
            lots.append(lot)
        }
        saveLots()
    }

    func removeLot(_ id: UUID) {
        lots.removeAll { $0.id == id && !$0.isBuiltIn }
        saveLots()
    }

    func markOpensFirst(_ id: UUID?) {
        for index in lots.indices {
            lots[index].opensFirst = lots[index].id == id
        }
        saveLots()
    }

    func lot(_ id: UUID) -> FruitLot? {
        lots.first { $0.id == id }
    }

    var customLotCount: Int {
        lots.filter { !$0.isBuiltIn }.count
    }

    func lots(linkedTo bowlID: String) -> [FruitLot] {
        lots.filter { $0.linkedBowlID == bowlID }
    }

    func saveHouseBowl(_ layout: BowlLayout) {
        if let index = houseBowls.firstIndex(where: { $0.id == layout.id }) {
            houseBowls[index] = layout
        } else {
            houseBowls.append(layout)
        }
        saveBowls()
    }

    func removeHouseBowl(_ id: String) {
        houseBowls.removeAll { $0.id == id }
        progress.records[id] = nil
        if progress.currentLayoutID == id { progress.currentLayoutID = nil }
        if progress.openPour?.layoutID == id { progress.openPour = nil }
        for index in lots.indices where lots[index].linkedBowlID == id {
            lots[index].linkedBowlID = nil
        }
        saveProgress()
        saveBowls()
        saveLots()
    }

    func setFolded(_ id: String, _ folded: Bool) {
        guard let index = houseBowls.firstIndex(where: { $0.id == id }) else { return }
        houseBowls[index].isFolded = folded
        saveBowls()
    }

    func draftSleeve() -> [FruitKind] {
        var sleeve: [FruitKind] = []
        if let first = lots.first(where: \.opensFirst) {
            sleeve += Array(repeating: first.kind, count: min(first.count, BowlLayout.sleeveCeiling))
        }
        while sleeve.count < 8 {
            sleeve.append(.satsuma)
        }
        return Array(sleeve.prefix(BowlLayout.sleeveCeiling))
    }

    private func saveProgress() {
        storage.save(progress, to: .progress)
    }

    private func saveNights() {
        storage.save(nightsFile, to: .nights)
    }

    private func saveLots() {
        storage.save(lots, to: .lots)
    }

    private func saveBowls() {
        storage.save(houseBowls, to: .bowls)
    }
}
