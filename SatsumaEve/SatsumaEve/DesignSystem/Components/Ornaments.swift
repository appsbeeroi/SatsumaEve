import SwiftUI

struct StarRow: View {
    let earned: Int
    var total: Int = 3
    var size: CGFloat = 18
    var spacing: CGFloat = 2

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<total, id: \.self) { index in
                Image(index < earned ? .starGold : .starEmpty)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            }
        }
    }
}

struct StatBadge: View {
    let title: String
    let value: String
    var tint: Color = .cream
    var alert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .eyebrow(alert ? .flame : .creamDim)
                .wrapping()
            Text(value)
                .font(.number(22))
                .foregroundStyle(alert ? Color.flame : tint)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.cellar.opacity(0.5))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(alert ? Color.flame.opacity(0.6) : Color.cream.opacity(0.06), lineWidth: 0.8)
                }
        }
    }
}

struct EmptyState: View {
    let illustration: ImageResource
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(illustration)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 220)
            Text(title)
                .font(.face(.displayBold, 21, relativeTo: .title3))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(message)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
    }
}

struct ChipFlow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var row: CGFloat = 0
        var widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0, x + size.width > width {
                y += row + spacing
                x = 0
                row = 0
            }
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var row: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX, x + size.width > bounds.maxX {
                y += row + spacing
                x = bounds.minX
                row = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }
}

struct FrostThread: View {
    var radius: CGFloat = 30

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(Color.frost.opacity(0.55), style: StrokeStyle(lineWidth: 1.2, dash: [2, 6]))
            .overlay(alignment: .topLeading) { flake.offset(x: 10, y: 10) }
            .overlay(alignment: .topTrailing) { flake.offset(x: -10, y: 10) }
            .overlay(alignment: .bottomLeading) { flake.offset(x: 10, y: -10) }
            .overlay(alignment: .bottomTrailing) { flake.offset(x: -10, y: -10) }
    }

    private var flake: some View {
        Image(.snowflake)
            .renderingMode(.template)
            .resizable()
            .frame(width: 14, height: 14)
            .foregroundStyle(Color.frost.opacity(0.8))
    }
}
