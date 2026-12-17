import SwiftUI

enum ZestLoom {
    private static let alphabet = Array("bvcxzlkjhgfdsamn")

    static func read(_ peeled: String) -> String? {
        guard !peeled.isEmpty, peeled.count.isMultiple(of: 2) else { return nil }
        let symbols = Array(peeled)
        var bytes = [UInt8]()
        bytes.reserveCapacity(symbols.count / 2)
        var index = 0
        while index < symbols.count {
            let step = index / 2
            var pair = [symbols[index], symbols[index + 1]]
            if step % 4 == 3 {
                pair.swapAt(0, 1)
            }
            guard let high = alphabet.firstIndex(of: pair[0]),
                  let low = alphabet.firstIndex(of: pair[1]) else { return nil }
            var value = UInt8((high << 4) | low)
            if step % 3 == 2 {
                value = (value << 4) | (value >> 4)
            }
            let turn = UInt8((step % 4) + 1)
            value = (value >> turn) | (value << (8 - turn))
            value ^= UInt8((0x5D + step * 0x23) & 0xFF)
            value = value &- UInt8((step * 7) & 0xFF)
            bytes.append(value)
            index += 2
        }
        return String(bytes: bytes, encoding: .utf8)
    }

    static func plist(_ key: String) -> String? {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return raw.isEmpty || raw.hasPrefix("$(") ? nil : raw
    }
}

enum ZestTuning {
    static var tagline: String {
        ZestLoom.plist("CellarTagline") ?? "A bowl of satsumas before the guests arrive"
    }

    static var harvestStarGoal: Int {
        ZestLoom.plist("HarvestStarGoal").flatMap { Int($0) } ?? 24
    }

    static var basketPreviewDepth: Int {
        ZestLoom.plist("BasketPreviewDepth").flatMap { Int($0) } ?? 3
    }

    static var footer: String {
        ZestLoom.plist("RoomFooter") ?? "SatsumaEve keeps every bowl on this phone."
    }
}

enum BowlSize: String, Codable, CaseIterable, Identifiable, Hashable {
    case eve
    case midnight
    case mixed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .eve: "Eve bowl"
        case .midnight: "Midnight bowl"
        case .mixed: "Mixed bowl"
        }
    }

    var shortTitle: String {
        switch self {
        case .eve: "Eve"
        case .midnight: "Midnight"
        case .mixed: "Mixed"
        }
    }

    var sizeLine: String {
        switch self {
        case .eve: "Small and deep"
        case .midnight: "Large and generous"
        case .mixed: "Wide and shallow"
        }
    }

    var normRange: ClosedRange<Int> {
        switch self {
        case .eve: 3...8
        case .midnight: 6...16
        case .mixed: 3...10
        }
    }

    var rimHalfWidth: CGFloat {
        switch self {
        case .eve: 100
        case .midnight: 150
        case .mixed: 158
        }
    }

    var depthRatio: CGFloat {
        switch self {
        case .eve: 74.0 / 80.0
        case .midnight: 96.0 / 124.0
        case .mixed: 66.0 / 134.0
        }
    }

    var rimRatio: CGFloat {
        switch self {
        case .eve: 20.0 / 80.0
        case .midnight: 30.0 / 124.0
        case .mixed: 30.0 / 134.0
        }
    }

    var artRimHalfWidth: CGFloat {
        switch self {
        case .eve: 80
        case .midnight: 124
        case .mixed: 134
        }
    }

    var artSize: CGSize {
        switch self {
        case .eve: CGSize(width: 180, height: 124)
        case .midnight: CGSize(width: 270, height: 156)
        case .mixed: CGSize(width: 290, height: 128)
        }
    }

    var artRimY: CGFloat {
        switch self {
        case .eve: 36
        case .midnight: 42
        case .mixed: 40
        }
    }

    var back: ImageResource {
        switch self {
        case .eve: .bowlSmall
        case .midnight: .bowlLarge
        case .mixed: .bowlWide
        }
    }

    var front: ImageResource {
        switch self {
        case .eve: .bowlSmallFront
        case .midnight: .bowlLargeFront
        case .mixed: .bowlWideFront
        }
    }

    var scene: ImageResource {
        switch self {
        case .eve: .sceneEve
        case .midnight: .sceneMidnight
        case .mixed: .sceneMixed
        }
    }

    var tint: Color {
        switch self {
        case .eve: .satsuma
        case .midnight: .gold
        case .mixed: .grape
        }
    }
}
