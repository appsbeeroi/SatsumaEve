import SwiftUI

@Observable
final class LaunchViewModel {
    enum Stage: Equatable {
        case intro
        case onboarding
        case main
    }

    struct FallingPiece: Identifiable {
        let id: Int
        let kind: FruitKind
        let lane: CGFloat
        let spin: Double
    }

    private let store = PourStore.shared
    private let router = TabRouter.shared
    private var hasStarted = false

    var stage: Stage = .intro
    var isTitleShown = false
    var isLineShown = false
    var filled = 0
    var dropping: [Int] = []

    let target = 12
    let pieces: [FallingPiece] = (0..<12).map { index in
        FallingPiece(id: index, kind: index % 5 == 3 ? .orange : .satsuma, lane: [0.0, -0.4, 0.35, -0.15, 0.5, 0.15, -0.5, 0.3, -0.25, 0.05, 0.42, -0.35][index], spin: Double(index * 47 % 180) - 90)
    }

    var greeting: String {
        let name = store.house.tableName
        return name.isEmpty ? "A bowl of satsumas before the guests arrive" : "\(name) is filling the bowl"
    }

    var openPourLine: String? {
        guard let pour = store.openPour, let layout = store.layout(pour.layoutID) else { return nil }
        let inBowl = pour.pieces.filter { !$0.isSpilled }.count
        return "A pour is still open: \(layout.title), \(inBowl) on the table, \(pour.spilled) in the gutter"
    }

    var fillLine: String {
        "Filling the bowl \(filled) of \(target)"
    }

    func start() {
        guard !hasStarted else { return }
        hasStarted = true
        SoundBoard.shared.play(.launch)
        withAnimation(.spring(response: 0.9, dampingFraction: 0.78).delay(0.1)) {
            isTitleShown = true
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.easeOut(duration: 0.6)) { isLineShown = true }
            for index in 0..<target {
                guard stage == .intro else { return }
                withAnimation(.easeIn(duration: 0.42)) {
                    dropping.append(index)
                }
                try? await Task.sleep(for: .milliseconds(180))
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    filled = index + 1
                }
            }
            try? await Task.sleep(for: .milliseconds(openPourLine == nil ? 700 : 1600))
            finish()
        }
    }

    func skip() {
        finish()
    }

    func continuePour() {
        router.selected = .pour
        finish()
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.8)) {
            stage = .main
        }
    }

    private func finish() {
        guard stage == .intro else { return }
        if store.openPour != nil {
            router.selected = .pour
        } else if let id = store.house.tonightSceneID, let scene = store.scene(id), store.isUnlocked(scene) {
            store.setCurrentLayout(store.firstUnfinished(in: scene).id)
        }
        withAnimation(.easeInOut(duration: 0.8)) {
            stage = store.house.isOnboarded ? .main : .onboarding
        }
    }
}
