import SwiftUI
import AppsFlyerLib

enum ZestLane: Equatable {
    case preparing
    case native
    case page
}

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
    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var introDone = false
    @ObservationIgnored private var arrival: ZestArrival = .none

    let glass = ZestGlass()

    var stage: Stage = .intro
    private(set) var lane: ZestLane = .preparing
    private(set) var holding = false
    private(set) var progress: Double = 0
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
        return name.isEmpty ? ZestTuning.tagline : "\(name) is filling the bowl"
    }

    var openPourLine: String? {
        guard let pour = store.openPour, let layout = store.layout(pour.layoutID) else { return nil }
        let inBowl = pour.pieces.filter { !$0.isSpilled }.count
        return "A pour is still open: \(layout.title), \(inBowl) on the table, \(pour.spilled) in the gutter"
    }

    var fillLine: String {
        "Filling the bowl \(filled) of \(target)"
    }

    init() {
        glass.onClose = { [weak self] in
            self?.closePage()
        }
        if let kept = ZestKeep.kept {
            arrival = .page(kept)
            glass.open(kept)
            lane = .page
        }
    }

    func begin() async {
        guard !hasStarted else { return }
        hasStarted = true
        if case .page = lane {
            await wakeOnly()
            return
        }
        holding = true
        start()
        Task { await depart() }
        Task { await runMeter() }
    }

    private func start() {
        SoundBoard.shared.play(.launch)
        withAnimation(.spring(response: 0.9, dampingFraction: 0.78).delay(0.1)) {
            isTitleShown = true
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard !introDone else { return }
            withAnimation(.easeOut(duration: 0.6)) { isLineShown = true }
            for index in 0..<target {
                guard !introDone else { return }
                withAnimation(.easeIn(duration: 0.42)) {
                    dropping.append(index)
                }
                try? await Task.sleep(for: .milliseconds(180))
                guard !introDone else { return }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    filled = index + 1
                }
            }
            try? await Task.sleep(for: .milliseconds(openPourLine == nil ? 700 : 1600))
            introDone = true
        }
    }

    func skip() {
        guard !introDone else { return }
        introDone = true
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            dropping = Array(0..<target)
            filled = target
            isTitleShown = true
            isLineShown = true
        }
    }

    func continuePour() {
        router.selected = .pour
        skip()
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.8)) {
            stage = .main
        }
    }

    private func depart() async {
        let mark = await ZestConsent.mark()
        ring()
        if let kept = ZestKeep.kept {
            accept(kept)
            return
        }
        let watch = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            guard !Task.isCancelled else { return }
            self?.giveUp()
        }
        let found = await ZestSounding.listen(mark)
        watch.cancel()
        if let found {
            accept(found)
        } else {
            giveUp()
        }
    }

    private func wakeOnly() async {
        _ = await ZestConsent.mark()
        ring()
    }

    private func ring() {
        let guest = AppsFlyerLib.shared().getAppsFlyerUID()
        ZestBell.bind(guest)
        ZestBell.ask()
    }

    private func accept(_ page: URL) {
        guard case .none = arrival else { return }
        arrival = .page(page)
        ZestKeep.keep(page)
        glass.open(page)
        lane = .page
    }

    private func giveUp() {
        guard case .none = arrival else { return }
        arrival = .native
    }

    private func runMeter() async {
        let began = Date()
        var lastTick = began
        while true {
            try? await Task.sleep(for: .milliseconds(33))
            if Task.isCancelled { return }
            let now = Date()
            let step = now.timeIntervalSince(lastTick)
            lastTick = now
            if destinationReady && introDone {
                progress += (1 - progress) * min(1, step / 0.45)
                if progress >= 0.997 {
                    progress = 1
                    reveal()
                    return
                }
            } else {
                let elapsed = now.timeIntervalSince(began)
                let aimed = 0.92 * (1 - exp(-elapsed / 7))
                if aimed > progress { progress = aimed }
            }
        }
    }

    private var destinationReady: Bool {
        switch arrival {
        case .none: false
        case .native: true
        case .page: glass.settled || glass.failed
        }
    }

    private func reveal() {
        if case .page = arrival {
            withAnimation(.easeInOut(duration: 0.5)) {
                holding = false
            }
            return
        }
        openNative()
    }

    private func closePage() {
        ZestKeep.release()
        openNative()
    }

    private func openNative() {
        if store.openPour != nil {
            router.selected = .pour
        } else if let id = store.house.tonightSceneID, let scene = store.scene(id), store.isUnlocked(scene) {
            store.setCurrentLayout(store.firstUnfinished(in: scene).id)
        }
        withAnimation(.easeInOut(duration: 0.8)) {
            stage = store.house.isOnboarded ? .main : .onboarding
            lane = .native
            holding = false
        }
    }
}

private enum ZestArrival: Equatable {
    case none
    case native
    case page(URL)
}
