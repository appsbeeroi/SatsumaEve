import Foundation

struct FruitLot: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var kind: FruitKind
    var count: Int
    var origin: String
    var isPacked: Bool
    var isBuiltIn: Bool
    var opensFirst: Bool
    var linkedBowlID: String?

    static let ceiling = 12

    var countLine: String {
        count == 1 ? "1 \(kind.title.lowercased())" : "\(count) \(kind.plural)"
    }

    static let builtIn: [FruitLot] = [
        FruitLot(
            id: UUID(uuidString: "6D1B8A52-3C1E-4F7B-9A0E-5C9D2B7E1A01") ?? UUID(),
            name: "Satsuma",
            kind: .satsuma,
            count: 12,
            origin: "The house crate, small and easy to peel",
            isPacked: true,
            isBuiltIn: true,
            opensFirst: false,
            linkedBowlID: nil
        ),
        FruitLot(
            id: UUID(uuidString: "6D1B8A52-3C1E-4F7B-9A0E-5C9D2B7E1A02") ?? UUID(),
            name: "Orange",
            kind: .orange,
            count: 6,
            origin: "The heavier ones that sit low in a wide bowl",
            isPacked: true,
            isBuiltIn: true,
            opensFirst: false,
            linkedBowlID: nil
        ),
    ]
}
