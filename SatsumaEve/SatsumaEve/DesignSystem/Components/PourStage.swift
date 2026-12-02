import SwiftUI

struct StageSpill: Identifiable, Hashable {
    let id: UUID
    let kind: FruitKind
    let x: CGFloat
}

struct PourStage: View {
    let bowl: BowlSize
    let bodies: [PourBody]
    let spills: [StageSpill]
    var source: PourSource?
    var sourceX: CGFloat = PourWorld.size.width / 2
    var cloth: ClothStyle = .garland
    var candle: CGPoint?
    var highlighted: UUID?
    var glowsGutter = false

    var body: some View {
        GeometryReader { proxy in
            let k = proxy.size.width / PourWorld.size.width
            ZStack(alignment: .topLeading) {
                clothBlock
                bowlImage(bowl.back, k: k)
                ForEach(bodies) { item in
                    fruit(item.kind, at: item.position, angle: item.angle, k: k, lit: item.id == highlighted)
                }
                bowlImage(bowl.front, k: k)
                gutterBlock(k: k)
                if let candle {
                    candleMark(at: candle, k: k)
                }
                if let source {
                    sourceBlock(source, k: k)
                }
                dressing(k: k)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .aspectRatio(PourWorld.size.width / PourWorld.size.height, contentMode: .fit)
    }

    private var clothBlock: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(
                LinearGradient(colors: [Color.panelRaised.opacity(0.75), Color.panel.opacity(0.85), Color.wine], startPoint: .top, endPoint: .bottom)
            )
            .overlay {
                RadialGradient(colors: [Color.flame.opacity(0.22), .clear], center: .init(x: 0.5, y: 0.72), startRadius: 4, endRadius: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [Color.gold.opacity(0.4), Color.cream.opacity(0.04)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
    }

    private func bowlImage(_ resource: ImageResource, k: CGFloat) -> some View {
        let world = PourWorld(bowl: bowl)
        let scale = bowl.rimHalfWidth / bowl.artRimHalfWidth
        let width = bowl.artSize.width * scale
        let height = bowl.artSize.height * scale
        let x = world.centerX - width / 2
        let y = world.rimY - bowl.artRimY * scale
        return Image(resource)
            .resizable()
            .frame(width: width * k, height: height * k)
            .offset(x: x * k, y: y * k)
            .allowsHitTesting(false)
    }

    private func fruit(_ kind: FruitKind, at point: CGPoint, angle: Double, k: CGFloat, lit: Bool) -> some View {
        Image(kind.image)
            .resizable()
            .frame(width: kind.artSide * k, height: kind.artSide * k)
            .rotationEffect(.degrees(angle))
            .shadow(color: lit ? Color.gold : .clear, radius: lit ? 10 : 0)
            .position(x: point.x * k, y: (point.y - kind.artLift) * k)
    }

    private func gutterBlock(k: CGFloat) -> some View {
        let top = PourWorld.floorY + 4
        return ZStack(alignment: .topLeading) {
            Image(.gutter)
                .resizable()
                .frame(width: (PourWorld.size.width - 16) * k, height: 44 * k)
                .offset(x: 8 * k, y: top * k)
                .shadow(color: glowsGutter ? Color.flame.opacity(0.7) : .clear, radius: 12)
            ForEach(Array(spills.enumerated()), id: \.element.id) { index, spill in
                Image(spill.kind.plainImage)
                    .resizable()
                    .frame(width: spill.kind.artSide * 0.62 * k, height: spill.kind.artSide * 0.62 * k)
                    .position(x: gutterX(index) * k, y: (top + 19) * k)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .allowsHitTesting(false)
    }

    private func gutterX(_ index: Int) -> CGFloat {
        Self.gutterX(index)
    }

    static func gutterX(_ index: Int) -> CGFloat {
        min(34 + CGFloat(index) * 23, PourWorld.size.width - 30)
    }

    private func candleMark(at point: CGPoint, k: CGFloat) -> some View {
        Image(.candle)
            .resizable()
            .frame(width: 38 * k, height: 60 * k)
            .opacity(0.9)
            .position(x: point.x * k, y: (point.y - 22) * k)
            .allowsHitTesting(false)
    }

    private func sourceBlock(_ source: PourSource, k: CGFloat) -> some View {
        ZStack {
            switch source {
            case .crate:
                Image(.crate)
                    .resizable()
                    .frame(width: 76 * k, height: 59 * k)
                    .position(x: sourceX * k, y: 4 * k)
            case .sleeve:
                Image(.sleeve)
                    .resizable()
                    .frame(width: 46 * k, height: 69 * k)
                    .position(x: sourceX * k, y: 52 * k)
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func dressing(k: CGFloat) -> some View {
        switch cloth {
        case .garland:
            Image(.garland)
                .resizable()
                .frame(width: PourWorld.size.width * k, height: 75 * k)
                .offset(y: -18 * k)
                .opacity(0.9)
                .allowsHitTesting(false)
        case .candles:
            ZStack(alignment: .topLeading) {
                Image(.candle).resizable().frame(width: 40 * k, height: 62 * k).offset(x: 2 * k, y: (PourWorld.floorY - 62) * k)
                Image(.candle).resizable().frame(width: 34 * k, height: 53 * k).offset(x: (PourWorld.size.width - 36) * k, y: (PourWorld.floorY - 53) * k)
            }
            .allowsHitTesting(false)
        case .frost:
            FrostThread()
                .padding(5)
                .allowsHitTesting(false)
        }
    }
}

struct MiniBowl: View {
    let bowl: BowlSize
    let pieces: [MiniPiece]

    var body: some View {
        let bodies = pieces.enumerated().map { index, piece in
            PourBody(id: UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index)) ?? UUID(), kind: piece.kind, position: CGPoint(x: piece.x, y: piece.y), velocity: .zero, angle: 0, restTime: 1, hasLanded: true)
        }
        let world = PourWorld(bowl: bowl)
        let top = world.rimY - 60
        GeometryReader { proxy in
            let k = proxy.size.width / PourWorld.size.width
            PourStage(bowl: bowl, bodies: bodies, spills: [], cloth: .frost)
                .frame(width: proxy.size.width, height: PourWorld.size.height * k)
                .offset(y: -top * k)
        }
        .aspectRatio(PourWorld.size.width / (PourWorld.floorY - top + 8), contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
