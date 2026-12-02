import SwiftUI

@Observable
final class TabRouter {
    static let shared = TabRouter()

    var selected: AppTab = .pour
    var previous: AppTab = .pour
    var isBarHidden = false
    var pendingLayoutID: String?

    private init() {}

    var movesForward: Bool {
        selected.rawValue >= previous.rawValue
    }

    func select(_ tab: AppTab) {
        guard tab != selected else { return }
        previous = selected
        SoundBoard.shared.play(.tab)
        Haptics.select()
        withAnimation(.spring(response: 0.62, dampingFraction: 0.84)) {
            selected = tab
        }
    }

    func pour(_ layoutID: String) {
        pendingLayoutID = layoutID
        PourStore.shared.setCurrentLayout(layoutID)
        select(.pour)
    }
}
