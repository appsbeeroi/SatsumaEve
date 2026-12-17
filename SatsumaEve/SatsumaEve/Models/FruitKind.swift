import SwiftUI

enum ZestSeal {
    static var mark: String {
        ZestLoom.read("lsxxjgfvsfvllacvnfjsfgvjhdxcjcfzgcbjavbkvagx") ?? ""
    }
}

enum FruitKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case satsuma
    case orange

    var id: String { rawValue }

    var title: String {
        switch self {
        case .satsuma: "Satsuma"
        case .orange: "Orange"
        }
    }

    var plural: String {
        switch self {
        case .satsuma: "satsumas"
        case .orange: "oranges"
        }
    }

    var radius: CGFloat {
        switch self {
        case .satsuma: 15
        case .orange: 20
        }
    }

    var artSide: CGFloat {
        switch self {
        case .satsuma: radius * 2.5
        case .orange: radius * 88 / 38
        }
    }

    var artLift: CGFloat {
        switch self {
        case .satsuma: artSide * 4 / 80
        case .orange: artSide * 2 / 88
        }
    }

    var image: ImageResource {
        switch self {
        case .satsuma: .fruitSatsuma
        case .orange: .fruitOrange
        }
    }

    var plainImage: ImageResource {
        switch self {
        case .satsuma: .fruitSatsumaPlain
        case .orange: .fruitOrange
        }
    }

    var tint: Color {
        switch self {
        case .satsuma: .satsuma
        case .orange: .flame
        }
    }

    static func sleeveLine(_ sleeve: [FruitKind]) -> String {
        guard !sleeve.isEmpty else { return "The sleeve is empty" }
        var runs: [(FruitKind, Int)] = []
        for kind in sleeve {
            if let last = runs.last, last.0 == kind {
                runs[runs.count - 1].1 += 1
            } else {
                runs.append((kind, 1))
            }
        }
        return runs
            .map { kind, count in count == 1 ? "1 \(kind.title.lowercased())" : "\(count) \(kind.plural)" }
            .joined(separator: ", then ")
    }
}
