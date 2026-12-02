import Foundation

enum SoundCue: String, Codable, CaseIterable, Identifiable {
    case drop
    case settle
    case spill
    case overfill
    case seal
    case star
    case tab
    case tap
    case toggle
    case unlock
    case launch
    case remove
    case save
    case timeout
    case tick

    var id: String { rawValue }

    static let adjustable: [SoundCue] = [.drop, .settle, .spill, .overfill, .seal, .star, .tab]

    var title: String {
        switch self {
        case .drop: "Drop"
        case .settle: "Settle"
        case .spill: "Spill"
        case .overfill: "Overfill"
        case .seal: "Seal"
        case .star: "Star"
        case .tab: "Tab change"
        case .tap: "Tap"
        case .toggle: "Toggle"
        case .unlock: "Bowl opens"
        case .launch: "Launch chime"
        case .remove: "Remove"
        case .save: "Save"
        case .timeout: "Clock ends"
        case .tick: "Tick"
        }
    }

    var line: String {
        switch self {
        case .drop: "A piece leaves the crate or the sleeve"
        case .settle: "A piece comes to rest inside the bowl"
        case .spill: "A piece rolls over the rim into the gutter"
        case .overfill: "More than the norm stayed in the bowl"
        case .seal: "The norm settled and the pour is sealed"
        case .star: "Each star you earn on the result card"
        case .tab: "Moving between the five rooms below"
        default: ""
        }
    }

    var volume: Float {
        switch self {
        case .tap, .toggle, .tick: 0.55
        case .settle: 0.7
        default: 0.9
        }
    }
}
