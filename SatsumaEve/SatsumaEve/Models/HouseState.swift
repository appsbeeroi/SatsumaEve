import Foundation

enum ClothStyle: String, Codable, CaseIterable, Identifiable {
    case garland
    case candles
    case frost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .garland: "Garland"
        case .candles: "Candles"
        case .frost: "Frost thread"
        }
    }

    var line: String {
        switch self {
        case .garland: "Warm bulbs hang over the far edge of the table"
        case .candles: "Two candles stand at the corners of the cloth"
        case .frost: "A thin frost thread runs around the cloth"
        }
    }
}

struct HouseState: Codable {
    var tableName: String = ""
    var hostName: String = ""
    var midnightLine: String = ""
    var isOnboarded = false
    var pinnedSceneID: String?
    var tonightSceneID: String?
    var cloth: ClothStyle = .garland
    var isMuted = false
    var silentCues: [SoundCue] = []
}
