import SwiftUI

enum PinDesk {
    static let ceiling = 3

    static func toggle(_ id: UUID, alert: (AlertContent) -> Void) {
        let store = PourStore.shared
        guard let night = store.night(id) else { return }
        if night.isPinned {
            SoundBoard.shared.play(.remove)
            Haptics.tap()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                store.unpin(id)
            }
            return
        }
        let pinned = store.pinnedNights
        guard pinned.count >= ceiling else {
            SoundBoard.shared.play(.save)
            Haptics.tap()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                store.pin(id)
            }
            return
        }
        SoundBoard.shared.play(.tap)
        let swaps = pinned.map { old in
            AlertAction("Replace \(old.layoutTitle), \(old.date.formatted(.dateTime.day().month(.abbreviated)))") {
                SoundBoard.shared.play(.save)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                    store.pin(id, replacing: old.id)
                }
            }
        }
        alert(AlertContent(
            title: "Three nights are pinned",
            message: "Only \(ceiling) nights stay at the top of the tally. Pick the one that makes room for \(night.layoutTitle).",
            mood: .festive,
            actions: swaps + [AlertAction("Leave them be", role: .quiet)]
        ))
    }
}
