import Foundation

struct BowlLayout: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var bowl: BowlSize
    var norm: Int
    var seconds: Int
    var spillLimit: Int
    var sleeve: [FruitKind]
    var sceneID: String?
    var isHouse: Bool
    var isFolded: Bool

    static let sleeveCeiling = 24

    var conditionLine: String {
        let limit = spillLimit == 0 ? "No spills allowed." : "Spill limit \(spillLimit)."
        return "Land \(norm) in the \(bowl.shortTitle.lowercased()) bowl. \(limit) Clock \(seconds) seconds."
    }

    var sleeveLine: String {
        FruitKind.sleeveLine(sleeve)
    }

    var hasOranges: Bool {
        sleeve.contains(.orange)
    }

    static func draft(sleeve: [FruitKind]) -> BowlLayout {
        BowlLayout(
            id: "house-" + UUID().uuidString.lowercased(),
            title: "",
            bowl: .eve,
            norm: 5,
            seconds: 45,
            spillLimit: 1,
            sleeve: sleeve,
            sceneID: nil,
            isHouse: true,
            isFolded: false
        )
    }
}

struct PourScene: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var subtitle: String
    var bowl: BowlSize
    var layouts: [BowlLayout]
}

struct SceneCatalog: Codable {
    var scenes: [PourScene]

    static let empty = SceneCatalog(scenes: [])
}
