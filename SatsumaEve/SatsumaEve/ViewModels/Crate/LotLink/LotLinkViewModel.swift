import SwiftUI

@Observable
final class LotLinkViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    let lotID: UUID
    var alert: AlertContent?
    var lastLine: String?

    init(lotID: UUID) {
        self.lotID = lotID
    }

    var lot: FruitLot? { store.lot(lotID) }

    var bowls: [BowlLayout] { store.visibleHouseBowls + store.foldedHouseBowls }

    var linkedBowl: BowlLayout? {
        lot?.linkedBowlID.flatMap(store.layout)
    }

    func isLinked(_ bowl: BowlLayout) -> Bool { lot?.linkedBowlID == bowl.id }

    func room(in bowl: BowlLayout) -> Int {
        max(0, BowlLayout.sleeveCeiling - bowl.sleeve.count)
    }

    func line(for bowl: BowlLayout) -> String {
        let room = room(in: bowl)
        let space = room == 0 ? "the sleeve is full" : room == 1 ? "room for 1 more" : "room for \(room) more"
        return "\(bowl.bowl.shortTitle) bowl · \(bowl.sleeve.count) in the sleeve, \(space)\(bowl.isFolded ? " · folded" : "")"
    }

    func toggleLink(_ bowl: BowlLayout) {
        guard var lot else { return }
        let linking = lot.linkedBowlID != bowl.id
        lot.linkedBowlID = linking ? bowl.id : nil
        SoundBoard.shared.play(linking ? .unlock : .remove)
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.saveLot(lot)
            lastLine = linking ? "\(lot.name) now points to \(bowl.title)" : "\(lot.name) no longer points anywhere"
        }
    }

    func askInsert() {
        guard let lot, let bowl = linkedBowl else { return }
        let room = room(in: bowl)
        guard room > 0 else {
            SoundBoard.shared.play(.remove)
            Haptics.warning()
            alert = AlertContent(
                title: "No room in the sleeve",
                message: "\(bowl.title) already carries \(BowlLayout.sleeveCeiling) pieces. Remove a few in the bowl editor first.",
                mood: .festive,
                actions: [AlertAction("All right", role: .quiet)]
            )
            return
        }
        let moving = min(room, lot.count)
        let piece = moving == 1 ? "1 \(lot.kind.title.lowercased())" : "\(moving) \(lot.kind.plural)"
        let cut = moving < lot.count ? " Only \(moving) of the \(lot.count) fit." : ""
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Add \(piece) to \(bowl.title)?",
            message: "They go to the end of the sleeve, after the \(bowl.sleeve.count) already there.\(cut)",
            mood: .festive,
            actions: [
                AlertAction("Not now", role: .quiet),
                AlertAction("Add them") { [weak self] in self?.insert(moving, of: lot.kind, into: bowl) },
            ]
        )
    }

    private func insert(_ moving: Int, of kind: FruitKind, into bowl: BowlLayout) {
        var changed = bowl
        changed.sleeve += Array(repeating: kind, count: moving)
        store.saveHouseBowl(changed)
        SoundBoard.shared.play(.save)
        Haptics.success()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            lastLine = "\(bowl.title) now drops \(changed.sleeve.count) pieces"
        }
    }
}
