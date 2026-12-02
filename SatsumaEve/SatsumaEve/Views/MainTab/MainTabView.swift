import SwiftUI

struct MainTabView: View {
    @State private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack {
            screenBlock
                .id(viewModel.selected)
                .transition(JuiceReveal.transition(origin: viewModel.origin, forward: viewModel.movesForward))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !viewModel.isBarHidden {
                RimTabBar(tabs: viewModel.tabs, selected: viewModel.selected, onSelect: viewModel.select)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: viewModel.isBarHidden)
        .screenBackground(.backgroundMain)
    }

    @ViewBuilder
    private var screenBlock: some View {
        switch viewModel.selected {
        case .pour:
            PourView()
        case .sideboard:
            SideboardView()
        case .crate:
            CrateView()
        case .tally:
            TallyView()
        case .room:
            RoomView()
        }
    }
}
