import SwiftUI

@Observable
final class HostCardViewModel: Identifiable {
    private let store = PourStore.shared

    let id = UUID()
    var tableName: String
    var hostName: String
    var midnightLine: String

    init() {
        let house = PourStore.shared.house
        tableName = house.tableName
        hostName = house.hostName
        midnightLine = house.midnightLine
    }

    var previewTable: String {
        let trimmed = tableName.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Your table" : trimmed
    }

    var previewHost: String {
        let trimmed = hostName.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "The host" : trimmed
    }

    var previewLine: String {
        let trimmed = midnightLine.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "No midnight line. The Pour tab stays quiet above the bowl." : trimmed
    }

    var issue: String? {
        if tableName.trimmingCharacters(in: .whitespaces).isEmpty { return "The table needs a name" }
        if hostName.trimmingCharacters(in: .whitespaces).isEmpty { return "The host needs a name" }
        return nil
    }

    var canSave: Bool { issue == nil }

    func suggestLine() {
        SoundBoard.shared.play(.toggle)
        let host = previewHost
        let lines = [
            "\(host) keeps the bowl full until midnight",
            "\(host) pours the last satsuma at twelve",
            "Not one piece on the floor at \(host)'s table",
            "\(host) counts them in, the guests count them out",
        ]
        let current = lines.firstIndex(of: midnightLine) ?? -1
        midnightLine = lines[(current + 1) % lines.count]
    }

    func save() -> Bool {
        guard canSave else {
            Haptics.warning()
            return false
        }
        store.updateHouse {
            $0.tableName = tableName.trimmingCharacters(in: .whitespaces)
            $0.hostName = hostName.trimmingCharacters(in: .whitespaces)
            $0.midnightLine = midnightLine.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        SoundBoard.shared.play(.save)
        Haptics.success()
        return true
    }
}
