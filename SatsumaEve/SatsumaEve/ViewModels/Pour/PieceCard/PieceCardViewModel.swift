import SwiftUI

@Observable
final class PieceCardViewModel {
    let kind: FruitKind
    let isInBowl: Bool
    let isResting: Bool
    let layoutTitle: String
    var note: String
    private let original: String
    private let onSave: (String) -> Void

    init(kind: FruitKind, isInBowl: Bool, isResting: Bool, layoutTitle: String, note: String, onSave: @escaping (String) -> Void) {
        self.kind = kind
        self.isInBowl = isInBowl
        self.isResting = isResting
        self.layoutTitle = layoutTitle
        self.note = note
        original = note
        self.onSave = onSave
    }

    var statusTitle: String {
        if isInBowl { return isResting ? "Resting in the bowl" : "Still rolling inside the bowl" }
        return isResting ? "Resting outside the rim" : "Still on its way"
    }

    var statusLine: String {
        isInBowl
            ? "This \(kind.title.lowercased()) counts toward the norm of \(layoutTitle) while it stays inside."
            : "This \(kind.title.lowercased()) does not count yet. If it reaches the table it rolls into the gutter."
    }

    var hasNote: Bool { !original.isEmpty }

    var canSave: Bool { note.trimmingCharacters(in: .whitespacesAndNewlines) != original }

    func save() {
        onSave(note)
    }

    func erase() {
        note = ""
        onSave("")
    }
}
