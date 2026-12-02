import SwiftUI

@Observable
final class KeptPourViewModel {
    struct Delta: Identifiable {
        let id: String
        let title: String
        let mine: String
        let theirs: String
        let better: Bool?
    }

    private let store = PourStore.shared
    private let router = TabRouter.shared

    let nightID: UUID
    var compareNote: String
    var alert: AlertContent?
    var editor: TallyEditorViewModel?

    init(nightID: UUID) {
        self.nightID = nightID
        compareNote = PourStore.shared.night(nightID)?.compareNote ?? ""
    }

    var night: KeptNight? { store.night(nightID) }

    var candidates: [KeptNight] {
        guard let night else { return [] }
        return store.nights.filter { $0.layoutID == night.layoutID && $0.id != night.id }
    }

    var compared: KeptNight? {
        night?.compareID.flatMap(store.night)
    }

    var canPourAgain: Bool {
        guard let night else { return false }
        return store.layout(night.layoutID) != nil
    }

    var noteChanged: Bool {
        compareNote.trimmingCharacters(in: .whitespacesAndNewlines) != (night?.compareNote ?? "")
    }

    var deltas: [Delta] {
        guard let night, let other = compared else { return [] }
        return [
            Delta(id: "stars", title: "Stars", mine: "\(night.stars)", theirs: "\(other.stars)", better: night.stars == other.stars ? nil : night.stars > other.stars),
            Delta(id: "spills", title: "Spilled", mine: "\(night.spilled)", theirs: "\(other.spilled)", better: night.spilled == other.spilled ? nil : night.spilled < other.spilled),
            Delta(id: "clock", title: "Left on clock", mine: "\(night.secondsLeft)s", theirs: "\(other.secondsLeft)s", better: night.secondsLeft == other.secondsLeft ? nil : night.secondsLeft > other.secondsLeft),
            Delta(id: "source", title: "Poured from", mine: night.source.title, theirs: other.source.title, better: nil),
        ]
    }

    var verdict: String? {
        let wins = deltas.compactMap(\.better)
        guard !wins.isEmpty || compared != nil else { return nil }
        let up = wins.filter { $0 }.count
        let down = wins.count - up
        if up == 0, down == 0 { return "An even match. Both nights went the same way." }
        if up > down { return "This night pours better on \(up == 1 ? "one count" : "\(up) counts")." }
        if down > up { return "The other night still holds the edge on \(down == 1 ? "one count" : "\(down) counts")." }
        return "Each night wins on its own count."
    }

    func shortDate(_ night: KeptNight) -> String {
        night.date.formatted(.dateTime.day().month(.abbreviated).hour().minute())
    }

    func togglePin() {
        PinDesk.toggle(nightID) { [weak self] content in
            self?.alert = content
        }
    }

    func compare(with other: KeptNight) {
        guard var night else { return }
        SoundBoard.shared.play(.toggle)
        Haptics.select()
        night.compareID = night.compareID == other.id ? nil : other.id
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            store.updateNight(night)
        }
    }

    func saveCompareNote() {
        guard var night else { return }
        night.compareNote = compareNote.trimmingCharacters(in: .whitespacesAndNewlines)
        store.updateNight(night)
        SoundBoard.shared.play(.save)
        Haptics.success()
    }

    func openEditor() {
        guard let night else { return }
        SoundBoard.shared.play(.tap)
        editor = TallyEditorViewModel(night: night)
    }

    func pourAgain() {
        guard let night else { return }
        router.pour(night.layoutID)
    }
}
