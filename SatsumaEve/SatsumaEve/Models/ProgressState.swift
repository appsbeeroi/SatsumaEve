import Foundation

struct LayoutRecord: Codable, Hashable {
    var bestStars: Int = 0
    var attempts: Int = 0
    var seals: Int = 0
    var bestSecondsLeft: Int?
    var fewestSpills: Int?
}

struct PieceState: Codable, Identifiable, Hashable {
    var id: UUID
    var kind: FruitKind
    var x: Double
    var y: Double
    var angle: Double
    var isSpilled: Bool
    var spillX: Double?
    var note: String
}

struct OpenPour: Codable, Hashable {
    var layoutID: String
    var source: PourSource
    var lean: ClothLean
    var dropped: Int
    var elapsed: Double
    var spilled: Int
    var pieces: [PieceState]
    var candle: CGPoint?
    var startedAt: Date
}

struct ProgressState: Codable {
    var records: [String: LayoutRecord] = [:]
    var openPour: OpenPour?
    var currentLayoutID: String?
}
