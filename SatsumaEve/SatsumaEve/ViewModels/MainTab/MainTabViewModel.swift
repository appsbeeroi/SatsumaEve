import SwiftUI

@Observable
final class MainTabViewModel {
    private let router = TabRouter.shared

    let tabs = AppTab.allCases

    var selected: AppTab { router.selected }

    var isBarHidden: Bool { router.isBarHidden }

    var origin: UnitPoint {
        UnitPoint(x: (CGFloat(selected.rawValue) + 0.5) / CGFloat(tabs.count), y: 1)
    }

    var movesForward: Bool { router.movesForward }

    func select(_ tab: AppTab) {
        router.select(tab)
    }
}
