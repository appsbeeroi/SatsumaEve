import SwiftUI

enum Typeface {
    case display
    case displayBold
    case displaySemi
    case text
    case textMedium
    case textSemi
    case textBold

    var name: String {
        switch self {
        case .display: "BricolageGrotesque-ExtraBold"
        case .displayBold: "BricolageGrotesque-Bold"
        case .displaySemi: "BricolageGrotesque-SemiBold"
        case .text: "Figtree-Regular"
        case .textMedium: "Figtree-Medium"
        case .textSemi: "Figtree-SemiBold"
        case .textBold: "Figtree-Bold"
        }
    }
}

extension Font {
    static func face(_ face: Typeface, _ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(face.name, size: size, relativeTo: style)
    }

    static func display(_ size: CGFloat) -> Font {
        .face(.display, size, relativeTo: .title)
    }

    static func label(_ size: CGFloat) -> Font {
        .face(.textSemi, size, relativeTo: .subheadline)
    }

    static func copy(_ size: CGFloat) -> Font {
        .face(.text, size, relativeTo: .body)
    }

    static func number(_ size: CGFloat) -> Font {
        .face(.display, size, relativeTo: .largeTitle).monospacedDigit()
    }
}

extension View {
    func eyebrow(_ color: Color = .creamDim) -> some View {
        font(.face(.textBold, 11, relativeTo: .caption))
            .tracking(1.4)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }

    func wrapping() -> some View {
        fixedSize(horizontal: false, vertical: true)
    }
}
