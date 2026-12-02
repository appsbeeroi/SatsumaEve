import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case pour
    case sideboard
    case crate
    case tally
    case room

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .pour: "Pour"
        case .sideboard: "Sideboard"
        case .crate: "Crate"
        case .tally: "Tally"
        case .room: "Room"
        }
    }

    var icon: ImageResource {
        switch self {
        case .pour: .tabPour
        case .sideboard: .tabSideboard
        case .crate: .tabCrate
        case .tally: .tabTally
        case .room: .tabRoom
        }
    }

    var activeIcon: ImageResource {
        switch self {
        case .pour: .tabPourFill
        case .sideboard: .tabSideboardFill
        case .crate: .tabCrateFill
        case .tally: .tabTallyFill
        case .room: .tabRoomFill
        }
    }

    var tint: Color {
        switch self {
        case .pour: .satsuma
        case .sideboard: .gold
        case .crate: .flame
        case .tally: .lemon
        case .room: .leaf
        }
    }
}
