import SwiftUI

@Observable
final class TallyEditorViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    private let original: KeptNight

    var guestLine: String
    var note: String
    var alert: AlertContent?

    init(night: KeptNight) {
        original = night
        guestLine = night.guestLine
        note = night.note
    }

    var title: String { original.layoutTitle }

    var dateLine: String { original.dateLine }

    var hasChanges: Bool {
        guestLine.trimmingCharacters(in: .whitespacesAndNewlines) != original.guestLine
            || note.trimmingCharacters(in: .whitespacesAndNewlines) != original.note
    }

    func save() {
        guard var night = store.night(original.id) else { return }
        night.guestLine = guestLine.trimmingCharacters(in: .whitespacesAndNewlines)
        night.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        store.updateNight(night)
        SoundBoard.shared.play(.save)
        Haptics.success()
    }

    func askDelete(onDone: @escaping () -> Void) {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Strike this night?",
            message: "\(original.layoutTitle) from \(original.dateLine) leaves the tally. Best stars on the bowl stay.",
            mood: .warning,
            actions: [
                AlertAction("Keep it", role: .quiet),
                AlertAction("Strike it", role: .destructive) { [weak self] in
                    guard let self else { return }
                    SoundBoard.shared.play(.remove)
                    self.store.removeNight(self.original.id)
                    onDone()
                },
            ]
        )
    }
}
