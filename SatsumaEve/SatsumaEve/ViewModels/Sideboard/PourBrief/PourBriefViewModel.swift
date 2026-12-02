import SwiftUI

@Observable
final class PourBriefViewModel {
    private let store = PourStore.shared
    private let router = TabRouter.shared

    let layoutID: String

    init(layoutID: String) {
        self.layoutID = layoutID
    }

    var layout: BowlLayout? { store.layout(layoutID) }

    var record: LayoutRecord { store.record(layoutID) }

    var eyebrow: String {
        guard let layout else { return "Pour brief" }
        if layout.isHouse { return "House bowl" }
        guard let scene = store.scene(for: layout), let index = scene.layouts.firstIndex(of: layout) else { return "Pour brief" }
        return "\(scene.title) · bowl \(index + 1) of \(scene.layouts.count)"
    }

    var isOnTable: Bool { store.openPour?.layoutID == layoutID }

    var otherOpenTitle: String? {
        guard let open = store.openPour, open.layoutID != layoutID else { return nil }
        return store.layout(open.layoutID)?.title
    }

    var pourTitle: String {
        isOnTable ? "Back to the open pour" : "Pour this bowl"
    }

    var bestLine: String {
        guard let seconds = record.bestSecondsLeft else { return "No seal yet" }
        return "\(seconds)s left"
    }

    var fewestLine: String {
        record.fewestSpills.map { "\($0)" } ?? "None yet"
    }

    var starRules: [(stars: Int, line: String)] {
        guard let layout else { return [] }
        let third = Int(ceil(Double(layout.seconds) / 3))
        return [
            (1, "Seal the bowl with exactly \(layout.norm) inside"),
            (2, "Seal it without a single spill"),
            (3, "Seal it clean with at least \(third) seconds on the clock"),
        ]
    }

    var linkedLots: [FruitLot] { store.lots(linkedTo: layoutID) }

    var otherLine: String? {
        otherOpenTitle.map { "\($0) is still open on the table. Starting here asks before it burns that attempt." }
    }

    func pour() {
        router.pour(layoutID)
    }
}
