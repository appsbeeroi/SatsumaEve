import Foundation

enum PourSource: String, Codable, CaseIterable, Identifiable {
    case crate
    case sleeve

    var id: String { rawValue }

    var title: String {
        switch self {
        case .crate: "Crate"
        case .sleeve: "Sleeve"
        }
    }

    var hint: String {
        switch self {
        case .crate: "Drops from high, lands hard and bounces more"
        case .sleeve: "Rolls out low and soft"
        }
    }

    var lockedLine: String {
        switch self {
        case .crate: "Pouring from the crate"
        case .sleeve: "Pouring from the sleeve"
        }
    }
}

enum ClothLean: String, Codable, CaseIterable, Identifiable {
    case left
    case level
    case right

    var id: String { rawValue }

    var title: String {
        switch self {
        case .left: "Lean left"
        case .level: "Level"
        case .right: "Lean right"
        }
    }

    var lockedLine: String {
        switch self {
        case .left: "The cloth leans left"
        case .level: "The cloth lies level"
        case .right: "The cloth leans right"
        }
    }

    var push: CGFloat {
        switch self {
        case .left: -110
        case .level: 0
        case .right: 110
        }
    }
}

enum PourOutcome: String, Codable {
    case sealed
    case overfill
    case spillLimit
    case clock
    case dry
    case cleared

    var title: String {
        switch self {
        case .sealed: "The bowl is sealed"
        case .overfill: "The bowl overflowed"
        case .spillLimit: "Too many left the rim"
        case .clock: "The clock ran out"
        case .dry: "The sleeve ran dry"
        case .cleared: "Pour cleared"
        }
    }

    func reason(norm: Int, landed: Int, spilled: Int, limit: Int) -> String {
        switch self {
        case .sealed:
            "Exactly \(norm) settled in the bowl."
        case .overfill:
            "\(landed) settled in the bowl, but the norm was \(norm)."
        case .spillLimit:
            "\(spilled) pieces reached the gutter, the limit was \(limit)."
        case .clock:
            "Only \(landed) of \(norm) had settled when the clock stopped."
        case .dry:
            "Every piece left the sleeve and only \(landed) of \(norm) stayed in the bowl."
        case .cleared:
            "You cleared the table before the bowl was full."
        }
    }
}
