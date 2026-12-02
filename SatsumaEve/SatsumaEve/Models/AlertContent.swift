import Foundation

struct AlertAction {
    enum Role {
        case primary
        case destructive
        case quiet
    }

    let title: String
    let role: Role
    let handler: () -> Void

    init(_ title: String, role: Role = .primary, handler: @escaping () -> Void = {}) {
        self.title = title
        self.role = role
        self.handler = handler
    }
}

struct AlertContent: Identifiable {
    enum Mood {
        case festive
        case warning
        case sealed
    }

    let id = UUID()
    let title: String
    let message: String
    let mood: Mood
    let actions: [AlertAction]
}
