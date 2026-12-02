import SwiftUI

@Observable
final class HouseBowlEditorViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    let isNew: Bool
    private let original: BowlLayout

    var title: String
    var bowl: BowlSize
    var norm: Int
    var seconds: Int
    var spillLimit: Int
    var sleeve: [FruitKind]
    var alert: AlertContent?

    static let secondsRange = 20...90
    static let limitRange = 0...4

    init(layout: BowlLayout?) {
        let base = layout ?? BowlLayout.draft(sleeve: PourStore.shared.draftSleeve())
        isNew = layout == nil
        original = base
        title = base.title
        bowl = base.bowl
        norm = base.norm
        seconds = base.seconds
        spillLimit = base.spillLimit
        sleeve = base.sleeve
    }

    var eyebrow: String { isNew ? "New house bowl" : "Edit house bowl" }

    var heading: String {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Untitled bowl" : trimmed
    }

    var minimumSleeve: Int { norm + spillLimit }

    var sleeveCountLine: String {
        "\(sleeve.count) of \(BowlLayout.sleeveCeiling) · needs at least \(minimumSleeve)"
    }

    var issues: [String] {
        var list: [String] = []
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            list.append("Give the bowl a name")
        }
        if !bowl.normRange.contains(norm) {
            list.append("The \(bowl.shortTitle.lowercased()) bowl holds a norm from \(bowl.normRange.lowerBound) to \(bowl.normRange.upperBound)")
        }
        if sleeve.count < minimumSleeve {
            let missing = minimumSleeve - sleeve.count
            list.append("Add \(missing == 1 ? "1 more piece" : "\(missing) more pieces") so the sleeve covers the norm and the spill limit")
        }
        if sleeve.count > BowlLayout.sleeveCeiling {
            list.append("A sleeve carries \(BowlLayout.sleeveCeiling) pieces at most")
        }
        return list
    }

    var canSave: Bool { issues.isEmpty }

    var canAdd: Bool { sleeve.count < BowlLayout.sleeveCeiling }

    var linkedLots: [FruitLot] { isNew ? [] : store.lots(linkedTo: original.id) }

    var crateLine: String {
        if let first = store.lots.first(where: \.opensFirst) {
            return "Starts with \(first.name), the lot marked to open first"
        }
        return "No lot is marked to open first, so the crate hands over satsumas"
    }

    var preview: BowlLayout {
        var layout = original
        layout.title = heading
        layout.bowl = bowl
        layout.norm = norm
        layout.seconds = seconds
        layout.spillLimit = spillLimit
        layout.sleeve = sleeve
        return layout
    }

    func setBowl(_ value: BowlSize) {
        bowl = value
        norm = min(max(norm, value.normRange.lowerBound), value.normRange.upperBound)
    }

    func setNorm(_ value: Int) {
        norm = min(max(value, bowl.normRange.lowerBound), bowl.normRange.upperBound)
    }

    func setSeconds(_ value: Int) {
        seconds = min(max(value, Self.secondsRange.lowerBound), Self.secondsRange.upperBound)
    }

    func setLimit(_ value: Int) {
        spillLimit = min(max(value, Self.limitRange.lowerBound), Self.limitRange.upperBound)
    }

    func add(_ kind: FruitKind) {
        guard canAdd else {
            Haptics.warning()
            return
        }
        SoundBoard.shared.play(.drop)
        Haptics.tap()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.7)) {
            sleeve.append(kind)
        }
    }

    func remove(at index: Int) {
        guard sleeve.indices.contains(index) else { return }
        SoundBoard.shared.play(.remove)
        Haptics.tap()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.75)) {
            _ = sleeve.remove(at: index)
        }
    }

    func flip(at index: Int) {
        guard sleeve.indices.contains(index) else { return }
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            sleeve[index] = sleeve[index] == .satsuma ? .orange : .satsuma
        }
    }

    func fillFromCrate() {
        SoundBoard.shared.play(.drop)
        Haptics.tap()
        var filled = store.draftSleeve()
        while filled.count < minimumSleeve, filled.count < BowlLayout.sleeveCeiling {
            filled.append(.satsuma)
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            sleeve = filled
        }
    }

    func askClearSleeve() {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Empty the sleeve?",
            message: "Every piece goes back to the crate. You can fill it again piece by piece.",
            mood: .warning,
            actions: [
                AlertAction("Keep them", role: .quiet),
                AlertAction("Empty it", role: .destructive) { [weak self] in
                    SoundBoard.shared.play(.remove)
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        self?.sleeve = []
                    }
                },
            ]
        )
    }

    func save() -> Bool {
        guard canSave else {
            Haptics.warning()
            return false
        }
        store.saveHouseBowl(preview)
        SoundBoard.shared.play(.save)
        Haptics.success()
        return true
    }
}
