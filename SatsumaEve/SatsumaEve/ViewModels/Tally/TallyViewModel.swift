import SwiftUI

@Observable
final class TallyViewModel {
    enum Filter: Hashable, CaseIterable {
        case all
        case threeStars
        case house
        case scene

        var title: String {
            switch self {
            case .all: "All"
            case .threeStars: "Three stars"
            case .house: "House bowls"
            case .scene: "This scene"
            }
        }
    }

    struct DetailTarget: Identifiable {
        let id: UUID
    }

    private let store = PourStore.shared

    var filter: Filter = .all
    var detail: DetailTarget?
    var paperEditor: PaperEditorViewModel?
    var alert: AlertContent?

    var eyebrow: String {
        let count = store.nights.count
        return count == 1 ? "1 night kept" : "\(count) nights kept"
    }

    var sceneTitle: String { store.sceneTitle(for: store.currentLayout) }

    var hasNights: Bool { !store.nights.isEmpty }

    var nights: [KeptNight] {
        switch filter {
        case .all: store.nights
        case .threeStars: store.nights.filter { $0.stars == 3 }
        case .house: store.nights.filter(\.isHouse)
        case .scene:
            store.currentLayout.isHouse
                ? store.nights.filter(\.isHouse)
                : store.nights.filter { !$0.isHouse && $0.sceneTitle == sceneTitle }
        }
    }

    var filterLine: String {
        switch filter {
        case .all: "Every sealed bowl, newest first"
        case .threeStars: "Only the clean, quick seals"
        case .house: "Bowls you set yourself"
        case .scene: "Nights from \(sceneTitle), the scene on the table now"
        }
    }

    var emptyFilterLine: String {
        switch filter {
        case .all: "Seal a bowl on the Pour tab and the night lands here."
        case .threeStars: "No three star seal yet. Seal clean with a third of the clock left."
        case .house: "No house bowl has been sealed yet."
        case .scene: "Nothing from \(sceneTitle) has been sealed yet."
        }
    }

    var pinned: [KeptNight] { store.pinnedNights }

    var papers: [PaperTally] { store.papers }

    var totalCount: Int { store.nights.count }

    var threeStarCount: Int { store.nights.filter { $0.stars == 3 }.count }

    var bestClockLine: String {
        store.nights.map(\.secondsLeft).max().map { "\($0)s" } ?? "None"
    }

    func open(_ night: KeptNight) {
        SoundBoard.shared.play(.tap)
        detail = DetailTarget(id: night.id)
    }

    func togglePin(_ night: KeptNight) {
        PinDesk.toggle(night.id) { [weak self] content in
            self?.alert = content
        }
    }

    func newPaper() {
        SoundBoard.shared.play(.tap)
        paperEditor = PaperEditorViewModel(paper: nil)
    }

    func edit(_ paper: PaperTally) {
        SoundBoard.shared.play(.tap)
        paperEditor = PaperEditorViewModel(paper: paper)
    }
}
