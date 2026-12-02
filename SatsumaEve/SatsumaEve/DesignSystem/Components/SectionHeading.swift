import SwiftUI

struct SectionHeading<Trailing: View>: View {
    let title: String
    var line: String?
    var tint: Color = .goldSoft
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(.snowflake)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(tint)
                    Text(title)
                        .font(.face(.displayBold, 20, relativeTo: .title3))
                        .foregroundStyle(Color.cream)
                        .wrapping()
                }
                if let line {
                    Text(line)
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wrapping()
                }
            }
            Spacer(minLength: 0)
            trailing()
        }
    }
}

extension SectionHeading where Trailing == EmptyView {
    init(title: String, line: String? = nil, tint: Color = .goldSoft) {
        self.init(title: title, line: line, tint: tint) { EmptyView() }
    }
}

struct PeelToggle: View {
    let isOn: Bool
    var tint: Color = .satsuma
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.select()
            withAnimation(.spring(response: 0.34, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [tint, tint.opacity(0.7)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.7)))
                    .overlay { Capsule(style: .continuous).strokeBorder(Color.cream.opacity(isOn ? 0.3 : 0.12), lineWidth: 0.8) }
                Image(isOn ? FruitKind.satsuma.plainImage : FruitKind.orange.image)
                    .resizable()
                    .frame(width: 26, height: 26)
                    .saturation(isOn ? 1 : 0)
                    .opacity(isOn ? 1 : 0.6)
                    .padding(3)
                    .shadow(color: .black.opacity(0.3), radius: 3, y: 1)
            }
            .frame(width: 58, height: 32)
        }
        .buttonStyle(PressableStyle(scale: 0.92))
    }
}

struct TagBadge: View {
    let title: String
    var tint: Color = .gold
    var ink: Color = .cellar

    var body: some View {
        Text(title)
            .font(.face(.textBold, 11, relativeTo: .caption))
            .tracking(0.6)
            .textCase(.uppercase)
            .foregroundStyle(ink)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Capsule(style: .continuous).fill(tint))
    }
}
