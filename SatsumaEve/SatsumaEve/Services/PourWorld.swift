import CoreGraphics
import Foundation

struct PourBody: Identifiable, Hashable {
    let id: UUID
    let kind: FruitKind
    var position: CGPoint
    var velocity: CGVector
    var angle: Double
    var restTime: Double
    var hasLanded: Bool

    var radius: CGFloat { kind.radius }
    var speed: CGFloat { hypot(velocity.dx, velocity.dy) }
}

enum PourEvent {
    case landed(UUID)
    case spilled(UUID, FruitKind, CGFloat)
    case knock(CGFloat)
}

final class PourWorld {
    static let size = CGSize(width: 360, height: 440)
    static let floorY: CGFloat = 392

    let bowl: BowlSize
    let centerX: CGFloat
    let rimHalfWidth: CGFloat
    let depth: CGFloat
    let rimY: CGFloat
    var lean: ClothLean = .level
    var source: PourSource = .crate

    private(set) var bodies: [PourBody] = []
    private var segments: [(CGPoint, CGPoint)] = []
    private var knockCooldown: Double = 0

    private let gravity: CGFloat = 1300
    private let substep: Double = 1.0 / 240.0

    init(bowl: BowlSize) {
        self.bowl = bowl
        centerX = Self.size.width / 2
        rimHalfWidth = bowl.rimHalfWidth
        depth = bowl.rimHalfWidth * bowl.depthRatio
        rimY = Self.floorY - depth
        dishDepth = bowl.rimHalfWidth * bowl.rimRatio * 1.3
        segments = Self.wall(centerX: centerX, rim: rimY, rx: rimHalfWidth * 0.97, depth: dishDepth)
            + Self.wall(centerX: centerX, rim: rimY, rx: rimHalfWidth, depth: depth)
    }

    let dishDepth: CGFloat

    var spawnY: CGFloat {
        source == .crate ? 34 : 96
    }

    var restitution: CGFloat {
        source == .crate ? 0.4 : 0.18
    }

    var isSettled: Bool {
        bodies.allSatisfy { $0.restTime > 0.4 }
    }

    var landedCount: Int {
        bodies.filter(isInBowl).count
    }

    func isInBowl(_ body: PourBody) -> Bool {
        abs(body.position.x - centerX) < rimHalfWidth
            && body.position.y > rimY - body.radius * 7
            && body.position.y < rimY + dishDepth
    }

    func spawn(kind: FruitKind, x: CGFloat, id: UUID = UUID()) -> PourBody {
        let spread: CGFloat = source == .crate ? 26 : 12
        let body = PourBody(
            id: id,
            kind: kind,
            position: CGPoint(x: x, y: spawnY),
            velocity: CGVector(dx: CGFloat.random(in: -spread...spread), dy: source == .crate ? 0 : 60),
            angle: Double.random(in: -30...30),
            restTime: 0,
            hasLanded: false
        )
        bodies.append(body)
        return body
    }

    func restore(_ pieces: [PieceState]) {
        bodies = pieces.filter { !$0.isSpilled }.map {
            PourBody(id: $0.id, kind: $0.kind, position: CGPoint(x: $0.x, y: $0.y), velocity: .zero, angle: $0.angle, restTime: 1, hasLanded: true)
        }
    }

    func clear() {
        bodies.removeAll()
    }

    func body(near point: CGPoint) -> PourBody? {
        bodies
            .filter { hypot($0.position.x - point.x, $0.position.y - point.y) < $0.radius + 10 }
            .min { hypot($0.position.x - point.x, $0.position.y - point.y) < hypot($1.position.x - point.x, $1.position.y - point.y) }
    }

    func step(_ delta: Double) -> [PourEvent] {
        var events: [PourEvent] = []
        var remaining = delta
        knockCooldown = max(0, knockCooldown - delta)
        while remaining > 0.000_01 {
            let dt = min(substep, remaining)
            remaining -= dt
            integrate(dt)
            for _ in 0..<3 {
                solveWalls(&events)
                solvePairs(&events)
            }
            collectSpills(&events)
            updateRest(dt, &events)
        }
        return events
    }

    private func integrate(_ dt: Double) {
        let t = CGFloat(dt)
        for index in bodies.indices {
            var body = bodies[index]
            body.velocity.dy += gravity * t
            body.velocity.dx += lean.push * t
            body.velocity.dx *= 1 - 0.18 * t
            body.velocity.dy *= 1 - 0.05 * t
            body.position.x += body.velocity.dx * t
            body.position.y += body.velocity.dy * t
            body.angle += Double(body.velocity.dx / body.radius * t) * 180 / .pi
            bodies[index] = body
        }
    }

    private func solveWalls(_ events: inout [PourEvent]) {
        for index in bodies.indices {
            var body = bodies[index]
            for (a, b) in segments {
                let closest = Self.closest(on: a, b, to: body.position)
                let dx = body.position.x - closest.x
                let dy = body.position.y - closest.y
                let distance = hypot(dx, dy)
                guard distance < body.radius, distance > 0.0001 else { continue }
                let nx = dx / distance
                let ny = dy / distance
                let push = body.radius - distance
                body.position.x += nx * push
                body.position.y += ny * push
                let normal = body.velocity.dx * nx + body.velocity.dy * ny
                if normal < 0 {
                    if -normal > 220 { knock(-normal, &events) }
                    let bounce = -normal > 60 ? restitution : 0
                    body.velocity.dx -= (1 + bounce) * normal * nx
                    body.velocity.dy -= (1 + bounce) * normal * ny
                    let tx = -ny
                    let ty = nx
                    let tangent = body.velocity.dx * tx + body.velocity.dy * ty
                    body.velocity.dx -= tangent * 0.04 * tx
                    body.velocity.dy -= tangent * 0.04 * ty
                }
            }
            bodies[index] = body
        }
    }

    private func solvePairs(_ events: inout [PourEvent]) {
        guard bodies.count > 1 else { return }
        for i in 0..<(bodies.count - 1) {
            for j in (i + 1)..<bodies.count {
                var a = bodies[i]
                var b = bodies[j]
                let dx = b.position.x - a.position.x
                let dy = b.position.y - a.position.y
                let distance = hypot(dx, dy)
                let reach = a.radius + b.radius
                guard distance < reach, distance > 0.0001 else { continue }
                let nx = dx / distance
                let ny = dy / distance
                let massA = a.radius * a.radius
                let massB = b.radius * b.radius
                let total = massA + massB
                let overlap = reach - distance
                a.position.x -= nx * overlap * massB / total
                a.position.y -= ny * overlap * massB / total
                b.position.x += nx * overlap * massA / total
                b.position.y += ny * overlap * massA / total
                let relative = (b.velocity.dx - a.velocity.dx) * nx + (b.velocity.dy - a.velocity.dy) * ny
                if relative < 0 {
                    if -relative > 260 { knock(-relative, &events) }
                    let impulse = -(1 + 0.12) * relative / (1 / massA + 1 / massB)
                    a.velocity.dx -= impulse / massA * nx
                    a.velocity.dy -= impulse / massA * ny
                    b.velocity.dx += impulse / massB * nx
                    b.velocity.dy += impulse / massB * ny
                }
                bodies[i] = a
                bodies[j] = b
            }
        }
    }

    private func collectSpills(_ events: inout [PourEvent]) {
        bodies.removeAll { body in
            let gone = body.position.y + body.radius >= Self.floorY
                || body.position.x < -body.radius
                || body.position.x > Self.size.width + body.radius
            if gone {
                events.append(.spilled(body.id, body.kind, min(max(body.position.x, 0), Self.size.width)))
            }
            return gone
        }
    }

    private func updateRest(_ dt: Double, _ events: inout [PourEvent]) {
        for index in bodies.indices {
            var body = bodies[index]
            if body.speed < 16 {
                body.restTime += dt
                if body.speed < 4 {
                    body.velocity = .zero
                }
            } else {
                body.restTime = 0
            }
            if !body.hasLanded, body.restTime > 0.25, isInBowl(body) {
                body.hasLanded = true
                events.append(.landed(body.id))
            }
            bodies[index] = body
        }
    }

    private func knock(_ strength: CGFloat, _ events: inout [PourEvent]) {
        guard knockCooldown == 0 else { return }
        knockCooldown = 0.09
        events.append(.knock(min(1, strength / 900)))
    }

    static func wall(centerX: CGFloat, rim: CGFloat, rx: CGFloat, depth: CGFloat) -> [(CGPoint, CGPoint)] {
        let bottom = rim + depth
        func cubic(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint, _ t: CGFloat) -> CGPoint {
            let u = 1 - t
            let x = u * u * u * p0.x + 3 * u * u * t * p1.x + 3 * u * t * t * p2.x + t * t * t * p3.x
            let y = u * u * u * p0.y + 3 * u * u * t * p1.y + 3 * u * t * t * p2.y + t * t * t * p3.y
            return CGPoint(x: x, y: y)
        }
        let left = (0...14).map { step in
            cubic(
                CGPoint(x: centerX - rx, y: rim - 2),
                CGPoint(x: centerX - rx, y: rim + depth * 0.7),
                CGPoint(x: centerX - rx * 0.55, y: bottom),
                CGPoint(x: centerX, y: bottom),
                CGFloat(step) / 14
            )
        }
        let right = left.reversed().map { CGPoint(x: 2 * centerX - $0.x, y: $0.y) }
        let points = left + right.dropFirst()
        return zip(points, points.dropFirst()).map { ($0, $1) }
    }

    static func closest(on a: CGPoint, _ b: CGPoint, to p: CGPoint) -> CGPoint {
        let abx = b.x - a.x
        let aby = b.y - a.y
        let length = abx * abx + aby * aby
        guard length > 0 else { return a }
        let t = max(0, min(1, ((p.x - a.x) * abx + (p.y - a.y) * aby) / length))
        return CGPoint(x: a.x + abx * t, y: a.y + aby * t)
    }
}
