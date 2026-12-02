import SwiftUI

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
