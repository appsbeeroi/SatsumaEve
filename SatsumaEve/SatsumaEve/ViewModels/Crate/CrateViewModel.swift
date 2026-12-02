import SwiftUI

@Observable
final class CrateViewModel {
    enum Shelf: Hashable, CaseIterable {
        case all
        case packed
        case table

        var title: String {
            switch self {
            case .all: "All"
            case .packed: "Packed"
            case .table: "On the table"
            }
        }
    }

    private let store = PourStore.shared

    var query = ""
    var shelf: Shelf = .all
    var editor: LotEditorViewModel?
    var link: LotLinkViewModel?
    var alert: AlertContent?

    var eyebrow: String {
        "\(store.customLotCount) of \(FruitLot.ceiling) own lots"
    }

    var lots: [FruitLot] {
        let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
        return store.lots
            .filter { lot in
                switch shelf {
                case .all: true
                case .packed: lot.isPacked
                case .table: !lot.isPacked
                }
            }
            .filter { lot in
                needle.isEmpty
                    || lot.name.lowercased().contains(needle)
                    || lot.origin.lowercased().contains(needle)
                    || lot.kind.title.lowercased().contains(needle)
            }
            .sorted { $0.opensFirst && !$1.opensFirst }
    }

    var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var emptyTitle: String {
        if isSearching { return "Nothing by that name" }
        return shelf == .table ? "Nothing on the table" : "The crate is bare"
    }

    var emptyMessage: String {
        if isSearching { return "No lot, origin or fruit matches \u{201C}\(query.trimmingCharacters(in: .whitespaces))\u{201D}. Try a shorter word." }
        return shelf == .table ? "Every lot is still packed. Unpack one to set it out for the guests." : "Pack a new lot to fill the crate."
    }

    var packedPieces: Int {
        store.lots.filter(\.isPacked).reduce(0) { $0 + $1.count }
    }

    var tablePieces: Int {
        store.lots.filter { !$0.isPacked }.reduce(0) { $0 + $1.count }
    }

    var canAdd: Bool { store.customLotCount < FruitLot.ceiling }

    var openerLine: String {
        if let lot = store.lots.first(where: \.opensFirst) {
            return "\(lot.name) opens first. New house bowls start their sleeve with it."
        }
        return "No lot opens first. Mark one and new house bowls start with it."
    }

    func bowlTitle(for lot: FruitLot) -> String? {
        lot.linkedBowlID.flatMap(store.layout)?.title
    }

    func newLot() {
        guard canAdd else {
            SoundBoard.shared.play(.remove)
            Haptics.warning()
            alert = AlertContent(
                title: "The crate is full",
                message: "It holds \(FruitLot.ceiling) lots of your own next to the satsumas and oranges. Remove one to pack another.",
                mood: .festive,
                actions: [AlertAction("All right", role: .quiet)]
            )
            return
        }
        SoundBoard.shared.play(.tap)
        editor = LotEditorViewModel(lot: nil)
    }

    func edit(_ lot: FruitLot) {
        SoundBoard.shared.play(.tap)
        editor = LotEditorViewModel(lot: lot)
    }

    func openLink(_ lot: FruitLot) {
        SoundBoard.shared.play(.tap)
        link = LotLinkViewModel(lotID: lot.id)
    }

    func togglePacked(_ lot: FruitLot) {
        var changed = lot
        changed.isPacked.toggle()
        SoundBoard.shared.play(changed.isPacked ? .save : .drop)
        store.saveLot(changed)
    }

    func toggleFirst(_ lot: FruitLot) {
        SoundBoard.shared.play(lot.opensFirst ? .remove : .unlock)
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            store.markOpensFirst(lot.opensFirst ? nil : lot.id)
        }
    }

    func askDelete(_ lot: FruitLot) {
        guard !lot.isBuiltIn else { return }
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Take \(lot.name) out?",
            message: "The lot leaves the crate. House bowls keep the pieces already in their sleeves.",
            mood: .warning,
            actions: [
                AlertAction("Keep it", role: .quiet),
                AlertAction("Take it out", role: .destructive) { [weak self] in
                    SoundBoard.shared.play(.remove)
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.84)) {
                        self?.store.removeLot(lot.id)
                    }
                },
            ]
        )
    }

    func clearSearch() {
        SoundBoard.shared.play(.toggle)
        query = ""
    }
}
