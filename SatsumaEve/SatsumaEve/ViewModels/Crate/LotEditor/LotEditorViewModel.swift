import SwiftUI

@Observable
final class LotEditorViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    let isNew: Bool
    private let original: FruitLot

    var name: String
    var kind: FruitKind
    var count: Int
    var origin: String
    var isPacked: Bool
    var opensFirst: Bool
    var alert: AlertContent?

    static let countRange = 1...24

    init(lot: FruitLot?) {
        let base = lot ?? FruitLot(id: UUID(), name: "", kind: .satsuma, count: 6, origin: "", isPacked: true, isBuiltIn: false, opensFirst: false, linkedBowlID: nil)
        isNew = lot == nil
        original = base
        name = base.name
        kind = base.kind
        count = base.count
        origin = base.origin
        isPacked = base.isPacked
        opensFirst = base.opensFirst
    }

    var isBuiltIn: Bool { original.isBuiltIn }

    var eyebrow: String {
        if isNew { return "New lot" }
        return isBuiltIn ? "House lot" : "Edit lot"
    }

    var heading: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Unnamed lot" : trimmed
    }

    var nameIssue: String? {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return "Give the lot a name" }
        let taken = store.lots.contains { $0.id != original.id && $0.name.lowercased() == trimmed.lowercased() }
        return taken ? "Another lot already carries this name" : nil
    }

    var canSave: Bool { nameIssue == nil }

    var linkedTitle: String? {
        original.linkedBowlID.flatMap(store.layout)?.title
    }

    func setCount(_ value: Int) {
        count = min(max(value, Self.countRange.lowerBound), Self.countRange.upperBound)
    }

    func setKind(_ value: FruitKind) {
        guard !isBuiltIn else { return }
        kind = value
    }

    func save() -> Bool {
        guard canSave else {
            Haptics.warning()
            return false
        }
        var lot = original
        lot.name = isBuiltIn ? original.name : name.trimmingCharacters(in: .whitespaces)
        lot.kind = isBuiltIn ? original.kind : kind
        lot.count = count
        lot.origin = origin.trimmingCharacters(in: .whitespacesAndNewlines)
        lot.isPacked = isPacked
        lot.opensFirst = false
        store.saveLot(lot)
        if opensFirst {
            store.markOpensFirst(lot.id)
        } else if original.opensFirst {
            store.markOpensFirst(nil)
        }
        SoundBoard.shared.play(.save)
        Haptics.success()
        return true
    }

    func askDelete(onDone: @escaping () -> Void) {
        guard !isBuiltIn, !isNew else { return }
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Take \(original.name) out?",
            message: "The lot leaves the crate. House bowls keep the pieces already in their sleeves.",
            mood: .warning,
            actions: [
                AlertAction("Keep it", role: .quiet),
                AlertAction("Take it out", role: .destructive) { [weak self] in
                    guard let self else { return }
                    SoundBoard.shared.play(.remove)
                    self.store.removeLot(self.original.id)
                    onDone()
                },
            ]
        )
    }
}
