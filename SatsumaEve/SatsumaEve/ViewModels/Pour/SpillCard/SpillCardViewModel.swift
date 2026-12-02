import SwiftUI

@Observable
final class SpillCardViewModel {
    let kind: FruitKind
    let sideLine: String
    let order: Int
    let limit: Int
    var note: String
    private let original: String
    private let onSave: (String) -> Void

    init(kind: FruitKind, sideLine: String, order: Int, limit: Int, note: String, onSave: @escaping (String) -> Void) {
        self.kind = kind
        self.sideLine = sideLine
        self.order = order
        self.limit = limit
        self.note = note
        original = note
        self.onSave = onSave
    }

    var orderLine: String {
        "Spill \(order) of a limit of \(limit). The count in the gutter stays as it is."
    }

    var isOverLimit: Bool { order > limit }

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
