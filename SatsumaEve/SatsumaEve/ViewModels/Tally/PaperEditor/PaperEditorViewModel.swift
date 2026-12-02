import SwiftUI

@Observable
final class PaperEditorViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    let isNew: Bool
    private let original: PaperTally

    var title: String
    var text: String
    var alert: AlertContent?

    init(paper: PaperTally?) {
        let base = paper ?? PaperTally(id: UUID(), title: "", text: "", date: .now)
        isNew = paper == nil
        original = base
        title = base.title
        text = base.text
    }

    var eyebrow: String { isNew ? "New paper tally" : "Paper tally" }

    var heading: String {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "A note on paper" : trimmed
    }

    var dateLine: String {
        original.date.formatted(.dateTime.day().month(.wide).year())
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
            && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hint: String? {
        if title.trimmingCharacters(in: .whitespaces).isEmpty { return "Head the note so it is easy to find" }
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Write down what happened at the table" }
        return nil
    }

    func save() -> Bool {
        guard canSave else {
            Haptics.warning()
            return false
        }
        var paper = original
        paper.title = title.trimmingCharacters(in: .whitespaces)
        paper.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if isNew { paper.date = .now }
        store.savePaper(paper)
        SoundBoard.shared.play(.save)
        Haptics.success()
        return true
    }

    func askDelete(onDone: @escaping () -> Void) {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Tear up this note?",
            message: "\(heading) leaves the tally for good.",
            mood: .warning,
            actions: [
                AlertAction("Keep it", role: .quiet),
                AlertAction("Tear it up", role: .destructive) { [weak self] in
                    guard let self else { return }
                    SoundBoard.shared.play(.remove)
                    self.store.removePaper(self.original.id)
                    onDone()
                },
            ]
        )
    }
}
