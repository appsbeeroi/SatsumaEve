import SwiftUI

@Observable
final class PourResultViewModel: Identifiable {
    struct Summary {
        let outcome: PourOutcome
        let layout: BowlLayout
        let landed: Int
        let spilled: Int
        let secondsLeft: Int
        let stars: Int
        let isNewBest: Bool
        let unlockedScene: String?
        let nightID: UUID?
        let hasNext: Bool
    }

    private let store = PourStore.shared

    let id = UUID()
    let summary: Summary
    var guestLine = ""
    var shownStars = 0
    private var hasRevealed = false

    init(summary: Summary) {
        self.summary = summary
    }

    var isSealed: Bool { summary.outcome == .sealed }

    var title: String { summary.outcome.title }

    var reason: String {
        summary.outcome.reason(norm: summary.layout.norm, landed: summary.landed, spilled: summary.spilled, limit: summary.layout.spillLimit)
    }

    var starLine: String {
        guard isSealed else { return "No stars this time. The best result for this bowl stays as it was." }
        switch summary.stars {
        case 3: return "Three stars: no spills and a third of the clock to spare."
        case 2: return "Two stars: not a single piece in the gutter."
        default: return "One star: the norm landed inside the limits."
        }
    }

    var unlockLine: String? {
        summary.unlockedScene.map { "The \($0) bowl is now open on the sideboard." }
    }

    var nextTitle: String {
        summary.hasNext ? "Next bowl" : "Back to the sideboard"
    }

    func reveal() {
        guard !hasRevealed else { return }
        hasRevealed = true
        if summary.unlockedScene != nil {
            SoundBoard.shared.play(.unlock)
        }
        Task { @MainActor in
            for index in 0..<summary.stars {
                try? await Task.sleep(for: .milliseconds(index == 0 ? 520 : 300))
                withAnimation(.spring(response: 0.42, dampingFraction: 0.55)) {
                    shownStars = index + 1
                }
                SoundBoard.shared.play(.star)
                Haptics.tap()
            }
        }
    }

    func keepLine() {
        guard let id = summary.nightID, var night = store.night(id) else { return }
        let line = guestLine.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty else { return }
        night.guestLine = line
        store.updateNight(night)
    }
}
