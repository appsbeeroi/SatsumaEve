import SwiftUI

@Observable
final class PourViewModel {
    enum Phase {
        case setup
        case running
        case finished
    }

    enum TouchMode {
        case aim
        case candle
    }

    struct PieceTarget: Identifiable {
        let id: UUID
        let isSpill: Bool
    }

    private let store = PourStore.shared
    private let router = TabRouter.shared
    private let ticker = FrameTicker()
    private var world: PourWorld
    private var touchStart: (point: CGPoint, time: Date)?
    private var touchMode: TouchMode = .aim
    private var lastDrop: Double = -1
    private var clock: Double = 0
    private var saveTimer: Double = 0
    private var lastTickSecond = -1

    var layout: BowlLayout
    var phase: Phase = .setup
    var source: PourSource = .crate
    var lean: ClothLean = .level
    var bodies: [PourBody] = []
    var spills: [StageSpill] = []
    var notes: [UUID: String] = [:]
    var spillSides: [UUID: CGFloat] = [:]
    var dropped = 0
    var elapsed: Double = 0
    var sourceX: CGFloat = PourWorld.size.width / 2
    var candle: CGPoint?
    var highlighted: UUID?
    var result: PourResultViewModel?
    var alert: AlertContent?
    var pieceTarget: PieceTarget?
    var landedLive = 0

    init() {
        let layout = PourStore.shared.currentLayout
        self.layout = layout
        world = PourWorld(bowl: layout.bowl)
        ticker.onFrame = { [weak self] delta in
            self?.tick(delta)
        }
    }

    var cloth: ClothStyle { store.house.cloth }

    var eyebrow: String {
        if layout.isHouse { return "House bowl" }
        guard let scene = store.scene(for: layout), let index = scene.layouts.firstIndex(of: layout) else { return "Bowl" }
        return "\(scene.title) · bowl \(index + 1) of \(scene.layouts.count)"
    }

    var bestStars: Int { store.record(layout.id).bestStars }

    var midnightLine: String? {
        let line = store.house.midnightLine.trimmingCharacters(in: .whitespaces)
        return line.isEmpty ? nil : line
    }

    var secondsLeft: Int {
        max(0, Int(ceil(Double(layout.seconds) - elapsed)))
    }

    var clockLine: String {
        String(format: "%d:%02d", secondsLeft / 60, secondsLeft % 60)
    }

    var isClockLow: Bool {
        phase == .running && secondsLeft <= 10
    }

    var landedLine: String { "\(landedLive)/\(layout.norm)" }

    var spillLine: String { "\(spills.count)/\(layout.spillLimit)" }

    var isSpillTight: Bool { spills.count >= layout.spillLimit && phase != .setup }

    var remaining: Int { max(0, layout.sleeve.count - dropped) }

    var upcoming: [FruitKind] {
        Array(layout.sleeve.dropFirst(dropped).prefix(8))
    }

    var sleeveLine: String {
        remaining == 1 ? "1 piece left in the \(source.title.lowercased())" : "\(remaining) pieces left in the \(source.title.lowercased())"
    }

    var isLocked: Bool { phase != .setup }

    var lockedLine: String {
        "\(source.lockedLine). \(lean.lockedLine)."
    }

    var meterLine: String {
        let gap = layout.norm - landedLive
        if gap > 0 { return gap == 1 ? "One more piece seals the bowl" : "\(gap) more pieces to the norm" }
        if gap == 0 { return "Right on the norm. Let the pile rest to seal it." }
        return gap == -1 ? "One piece over the norm" : "\(-gap) pieces over the norm"
    }

    var candleTitle: String {
        candle == nil ? "Candle mark" : "Lift candle"
    }

    var setupHint: String {
        source.hint
    }

    func appear() {
        if let pending = router.pendingLayoutID {
            router.pendingLayoutID = nil
            if let open = store.openPour, open.layoutID != pending, store.layout(open.layoutID) != nil {
                askToSwitch(from: open, to: pending)
                restore(open)
            } else if let open = store.openPour, open.layoutID == pending {
                restore(open)
            } else if let next = store.layout(pending) {
                reset(to: next)
            }
        } else if phase == .setup, bodies.isEmpty, let open = store.openPour, let _ = store.layout(open.layoutID) {
            restore(open)
        } else if phase == .setup, bodies.isEmpty {
            reset(to: store.currentLayout)
        }
        ticker.start()
    }

    func disappear() {
        persist()
        ticker.stop()
    }

    func persist() {
        guard phase == .running else { return }
        store.saveOpenPour(snapshot())
    }

    func chooseSource(_ value: PourSource) {
        guard !isLocked else { return }
        source = value
        world.source = value
    }

    func chooseLean(_ value: ClothLean) {
        guard !isLocked else { return }
        lean = value
        world.lean = value
    }

    func toggleCandle() {
        SoundBoard.shared.play(.toggle)
        Haptics.tap()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            candle = candle == nil ? CGPoint(x: world.centerX, y: world.rimY - 46) : nil
        }
        persist()
    }

    func touchChanged(_ point: CGPoint) {
        if touchStart == nil {
            touchStart = (point, .now)
            if let candle, hypot(candle.x - point.x, candle.y - 22 - point.y) < 34 {
                touchMode = .candle
            } else {
                touchMode = .aim
                highlighted = world.body(near: point)?.id
            }
        }
        switch touchMode {
        case .candle:
            candle = CGPoint(x: clampX(point.x), y: min(max(point.y, 70), PourWorld.floorY - 10))
        case .aim:
            if let start = touchStart, hypot(point.x - start.point.x, point.y - start.point.y) > 10 {
                highlighted = nil
            }
            withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.86)) {
                sourceX = clampX(point.x)
            }
        }
    }

    func touchEnded(_ point: CGPoint) {
        defer {
            touchStart = nil
            highlighted = nil
        }
        guard let start = touchStart else { return }
        let moved = hypot(point.x - start.point.x, point.y - start.point.y)
        let held = Date.now.timeIntervalSince(start.time)
        if touchMode == .aim, start.point.y > PourWorld.floorY, moved < 12 {
            let hit = spills.indices.min { abs(PourStage.gutterX($0) - point.x) < abs(PourStage.gutterX($1) - point.x) }
            if let hit, abs(PourStage.gutterX(hit) - point.x) < 20 {
                openSpill(spills[hit].id)
            }
            return
        }
        switch touchMode {
        case .candle:
            if moved < 6 {
                toggleCandle()
            } else {
                Haptics.tap()
                persist()
            }
        case .aim:
            if moved < 10, held > 0.45, let body = world.body(near: start.point) {
                SoundBoard.shared.play(.tap)
                Haptics.thud(0.5)
                pieceTarget = PieceTarget(id: body.id, isSpill: false)
                return
            }
            drop()
        }
    }

    func openSpill(_ id: UUID) {
        SoundBoard.shared.play(.tap)
        pieceTarget = PieceTarget(id: id, isSpill: true)
    }

    func piece(_ id: UUID) -> PourBody? {
        bodies.first { $0.id == id }
    }

    func spill(_ id: UUID) -> StageSpill? {
        spills.first { $0.id == id }
    }

    func isResting(_ id: UUID) -> Bool {
        guard let body = piece(id) else { return false }
        return body.restTime > 0.3
    }

    func isInBowl(_ id: UUID) -> Bool {
        guard let body = piece(id) else { return false }
        return world.isInBowl(body)
    }

    func spillSide(_ id: UUID) -> String {
        guard let x = spillSides[id] else { return "It rolled off the table" }
        return x < world.centerX ? "It left over the left side of the rim" : "It left over the right side of the rim"
    }

    func saveNote(_ text: String, for id: UUID) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        notes[id] = trimmed.isEmpty ? nil : trimmed
        SoundBoard.shared.play(trimmed.isEmpty ? .remove : .save)
        persist()
    }

    func askClear() {
        SoundBoard.shared.play(.tap)
        alert = AlertContent(
            title: "Clear this pour?",
            message: phase == .running
                ? "Every piece goes back to the crate and this attempt counts as burned. Your best stars stay."
                : "The table is wiped and the bowl starts empty again.",
            mood: .warning,
            actions: [
                AlertAction("Keep pouring", role: .quiet),
                AlertAction("Clear pour", role: .destructive) { [weak self] in self?.clear() },
            ]
        )
    }

    func pourAgain() {
        result = nil
        reset(to: layout)
    }

    func nextBowl() {
        result = nil
        if let next = store.nextLayout(after: layout) {
            reset(to: next)
        } else {
            reset(to: layout)
            router.select(.sideboard)
        }
    }

    func backToSideboard() {
        result = nil
        reset(to: layout)
        router.select(.sideboard)
    }

    private func clear() {
        if phase == .running {
            store.finishAttempt(layout: layout, outcome: .cleared, stars: 0, secondsLeft: secondsLeft, spilled: spills.count)
        }
        SoundBoard.shared.play(.remove)
        withAnimation(.easeInOut(duration: 0.4)) {
            reset(to: layout)
        }
    }

    private func askToSwitch(from open: OpenPour, to pending: String) {
        guard let openLayout = store.layout(open.layoutID), let next = store.layout(pending) else { return }
        alert = AlertContent(
            title: "A pour is still open",
            message: "\(openLayout.title) has pieces on the table. Starting \(next.title) burns that attempt.",
            mood: .warning,
            actions: [
                AlertAction("Keep the open pour", role: .quiet),
                AlertAction("Start \(next.title)") { [weak self] in
                    guard let self else { return }
                    self.store.finishAttempt(layout: openLayout, outcome: .cleared, stars: 0, secondsLeft: 0, spilled: open.spilled)
                    self.reset(to: next)
                },
            ]
        )
    }

    private func reset(to next: BowlLayout) {
        layout = next
        world = PourWorld(bowl: next.bowl)
        world.source = source
        world.lean = lean
        bodies = []
        spills = []
        notes = [:]
        spillSides = [:]
        dropped = 0
        elapsed = 0
        lastDrop = -1
        landedLive = 0
        lastTickSecond = -1
        candle = nil
        phase = .setup
        sourceX = world.centerX
        store.setCurrentLayout(next.id)
        store.saveOpenPour(nil)
    }

    private func restore(_ open: OpenPour) {
        guard let saved = store.layout(open.layoutID) else { return }
        layout = saved
        source = open.source
        lean = open.lean
        world = PourWorld(bowl: saved.bowl)
        world.source = open.source
        world.lean = open.lean
        world.restore(open.pieces)
        bodies = world.bodies
        spills = open.pieces.filter(\.isSpilled).map { StageSpill(id: $0.id, kind: $0.kind, x: $0.spillX ?? 0) }
        spillSides = Dictionary(uniqueKeysWithValues: open.pieces.compactMap { piece in piece.spillX.map { (piece.id, CGFloat($0)) } })
        notes = Dictionary(uniqueKeysWithValues: open.pieces.compactMap { $0.note.isEmpty ? nil : ($0.id, $0.note) })
        dropped = open.dropped
        elapsed = open.elapsed
        candle = open.candle
        landedLive = world.landedCount
        phase = .running
        sourceX = world.centerX
    }

    private func snapshot() -> OpenPour {
        let live = bodies.map {
            PieceState(id: $0.id, kind: $0.kind, x: $0.position.x, y: $0.position.y, angle: $0.angle, isSpilled: false, spillX: nil, note: notes[$0.id] ?? "")
        }
        let gone = spills.map {
            PieceState(id: $0.id, kind: $0.kind, x: $0.x, y: PourWorld.floorY, angle: 0, isSpilled: true, spillX: spillSides[$0.id].map(Double.init), note: notes[$0.id] ?? "")
        }
        return OpenPour(layoutID: layout.id, source: source, lean: lean, dropped: dropped, elapsed: elapsed, spilled: spills.count, pieces: live + gone, candle: candle, startedAt: .now)
    }

    private func clampX(_ x: CGFloat) -> CGFloat {
        min(max(x, 26), PourWorld.size.width - 26)
    }

    private func drop() {
        guard phase != .finished, dropped < layout.sleeve.count, elapsed < Double(layout.seconds) else {
            if phase != .finished, remaining == 0 {
                Haptics.warning()
            }
            return
        }
        guard clock - lastDrop > 0.2 else { return }
        lastDrop = clock
        if phase == .setup {
            phase = .running
            world.source = source
            world.lean = lean
        }
        let kind = layout.sleeve[dropped]
        _ = world.spawn(kind: kind, x: sourceX)
        dropped += 1
        bodies = world.bodies
        SoundBoard.shared.play(.drop)
        Haptics.tap()
        persist()
    }

    private func tick(_ delta: Double) {
        clock += delta
        guard phase != .finished else { return }
        let events = world.step(delta)
        for event in events {
            switch event {
            case .landed:
                SoundBoard.shared.play(.settle)
            case let .spilled(id, kind, x):
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    spills.append(StageSpill(id: id, kind: kind, x: x))
                }
                spillSides[id] = x
                SoundBoard.shared.play(.spill)
                Haptics.thud(0.9)
                persist()
            case let .knock(strength):
                if strength > 0.35 { Haptics.thud(strength) }
            }
        }
        bodies = world.bodies
        landedLive = world.landedCount
        guard phase == .running else { return }
        elapsed += delta
        saveTimer += delta
        if saveTimer > 2 {
            saveTimer = 0
            persist()
        }
        if secondsLeft <= 5, secondsLeft != lastTickSecond, secondsLeft > 0 {
            lastTickSecond = secondsLeft
            SoundBoard.shared.play(.tick)
        }
        if spills.count > layout.spillLimit {
            finish(.spillLimit)
            return
        }
        if elapsed >= Double(layout.seconds) {
            finish(.clock)
            return
        }
        guard dropped > 0, world.isSettled else { return }
        let landed = world.landedCount
        if landed > layout.norm {
            finish(.overfill)
        } else if landed == layout.norm {
            finish(.sealed)
        } else if dropped == layout.sleeve.count {
            finish(.dry)
        }
    }

    private func finish(_ outcome: PourOutcome) {
        phase = .finished
        let landed = world.landedCount
        let left = secondsLeft
        var stars = 0
        if outcome == .sealed {
            stars = 1
            if spills.isEmpty { stars = 2 }
            if spills.isEmpty, Double(left) >= Double(layout.seconds) / 3 { stars = 3 }
        }
        let previousBest = store.record(layout.id).bestStars
        let unlocked = store.finishAttempt(layout: layout, outcome: outcome, stars: stars, secondsLeft: left, spilled: spills.count)
        var nightID: UUID?
        if outcome == .sealed {
            let night = KeptNight(
                id: UUID(),
                layoutID: layout.id,
                layoutTitle: layout.title,
                sceneTitle: store.sceneTitle(for: layout),
                bowl: layout.bowl,
                isHouse: layout.isHouse,
                norm: layout.norm,
                landed: landed,
                spilled: spills.count,
                spillLimit: layout.spillLimit,
                seconds: layout.seconds,
                secondsLeft: left,
                stars: stars,
                source: source,
                guestLine: "",
                note: "",
                date: .now,
                pieces: bodies.filter(world.isInBowl).map { MiniPiece(kind: $0.kind, x: $0.position.x, y: $0.position.y) },
                pinnedAt: nil,
                compareID: nil,
                compareNote: ""
            )
            store.addNight(night)
            nightID = night.id
            SoundBoard.shared.play(.seal)
            Haptics.success()
        } else {
            SoundBoard.shared.play(outcome == .overfill ? .overfill : .timeout)
            Haptics.warning()
        }
        let summary = PourResultViewModel.Summary(
            outcome: outcome,
            layout: layout,
            landed: landed,
            spilled: spills.count,
            secondsLeft: left,
            stars: stars,
            isNewBest: stars > previousBest,
            unlockedScene: unlocked?.title,
            nightID: nightID,
            hasNext: store.nextLayout(after: layout) != nil
        )
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.35)) {
            result = PourResultViewModel(summary: summary)
        }
    }
}
