import SwiftUI

@Observable
final class PracticeBowlViewModel: Identifiable {
    struct Verdict: Identifiable {
        let id: UUID
        let kind: FruitKind
        let stayed: Bool
    }

    private let ticker = FrameTicker()
    private var world: PourWorld
    private var pending: [UUID: FruitKind] = [:]
    private var waiting: [UUID: Double] = [:]

    let id = UUID()
    var bowl: BowlSize = .eve
    var kind: FruitKind = .satsuma
    var source: PourSource = .crate
    var sourceX: CGFloat = PourWorld.size.width / 2
    var bodies: [PourBody] = []
    var spills: [StageSpill] = []
    var verdicts: [Verdict] = []
    var flash: Verdict?

    init() {
        world = PourWorld(bowl: .eve)
        ticker.onFrame = { [weak self] delta in
            self?.tick(delta)
        }
    }

    var cloth: ClothStyle { PourStore.shared.house.cloth }

    var stayedCount: Int { verdicts.filter(\.stayed).count }

    var leftCount: Int { verdicts.count - stayedCount }

    func start() { ticker.start() }

    func stop() { ticker.stop() }

    func setBowl(_ value: BowlSize) {
        bowl = value
        reset()
    }

    func setSource(_ value: PourSource) {
        source = value
        world.source = value
    }

    func aim(_ x: CGFloat) {
        sourceX = min(max(x, 26), PourWorld.size.width - 26)
    }

    func drop(at x: CGFloat) {
        aim(x)
        if world.bodies.count >= 14 {
            world.clear()
            bodies = []
            spills = []
            pending = [:]
            waiting = [:]
        }
        let body = world.spawn(kind: kind, x: sourceX)
        pending[body.id] = kind
        waiting[body.id] = 0
        bodies = world.bodies
        SoundBoard.shared.play(.drop)
        Haptics.tap()
    }

    func reset() {
        SoundBoard.shared.play(.remove)
        world = PourWorld(bowl: bowl)
        world.source = source
        bodies = []
        spills = []
        verdicts = []
        pending = [:]
        waiting = [:]
        flash = nil
        sourceX = world.centerX
    }

    private func tick(_ delta: Double) {
        let events = world.step(delta)
        for event in events {
            switch event {
            case .landed:
                SoundBoard.shared.play(.settle)
            case let .spilled(id, kind, x):
                spills.append(StageSpill(id: id, kind: kind, x: x))
                SoundBoard.shared.play(.spill)
                Haptics.thud(0.8)
                judge(id, stayed: false)
            case .knock:
                break
            }
        }
        bodies = world.bodies
        for (id, time) in waiting {
            guard let body = world.bodies.first(where: { $0.id == id }) else { continue }
            waiting[id] = time + delta
            if body.restTime > 0.45 || time > 6 {
                judge(id, stayed: world.isInBowl(body))
            }
        }
    }

    private func judge(_ id: UUID, stayed: Bool) {
        guard let kind = pending.removeValue(forKey: id) else { return }
        waiting[id] = nil
        let verdict = Verdict(id: id, kind: kind, stayed: stayed)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            verdicts.insert(verdict, at: 0)
            if verdicts.count > 8 { verdicts.removeLast() }
            flash = verdict
        }
        if stayed { Haptics.select() }
    }
}
