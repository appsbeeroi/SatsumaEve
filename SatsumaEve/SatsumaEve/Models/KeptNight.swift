import Foundation

struct MiniPiece: Codable, Hashable {
    var kind: FruitKind
    var x: Double
    var y: Double
}

struct KeptNight: Codable, Identifiable, Hashable {
    var id: UUID
    var layoutID: String
    var layoutTitle: String
    var sceneTitle: String
    var bowl: BowlSize
    var isHouse: Bool
    var norm: Int
    var landed: Int
    var spilled: Int
    var spillLimit: Int
    var seconds: Int
    var secondsLeft: Int
    var stars: Int
    var source: PourSource
    var guestLine: String
    var note: String
    var date: Date
    var pieces: [MiniPiece]
    var pinnedAt: Date?
    var compareID: UUID?
    var compareNote: String

    var isPinned: Bool { pinnedAt != nil }

    var dateLine: String {
        date.formatted(.dateTime.day().month(.wide).year().hour().minute())
    }

    var statsLine: String {
        "\(landed) of \(norm) in the bowl, \(spilled) spilled, \(secondsLeft) seconds left"
    }
}

struct PaperTally: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var text: String
    var date: Date
}

struct NightsFile: Codable {
    var nights: [KeptNight] = []
    var papers: [PaperTally] = []
}
