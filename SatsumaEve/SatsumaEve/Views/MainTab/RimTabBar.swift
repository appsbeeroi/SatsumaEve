import SwiftUI

struct RimTabBar: View {
    let tabs: [AppTab]
    let selected: AppTab
    let onSelect: (AppTab) -> Void

    @Namespace private var fruit

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs) { tab in
                itemBlock(tab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background { plateBlock }
        .padding(.horizontal, 16)
        .padding(.bottom, 2)
    }

    private var plateBlock: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 26, bottomLeadingRadius: 34, bottomTrailingRadius: 34, topTrailingRadius: 26, style: .continuous)
        return shape
            .fill(.ultraThinMaterial)
            .environment(\.colorScheme, .dark)
            .overlay { shape.fill(LinearGradient(colors: [Color.panelRaised.opacity(0.82), Color.wine.opacity(0.94)], startPoint: .top, endPoint: .bottom)) }
            .overlay(alignment: .top) {
                Capsule()
                    .fill(LinearGradient(colors: [Color.gold.opacity(0.1), Color.goldSoft.opacity(0.85), Color.gold.opacity(0.1)], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 1.6)
                    .padding(.horizontal, 26)
            }
            .overlay { shape.strokeBorder(Color.cream.opacity(0.08), lineWidth: 0.8) }
            .shadow(color: Color.cellar.opacity(0.8), radius: 22, y: 12)
            .shadow(color: selected.tint.opacity(0.16), radius: 28)
    }

    private func itemBlock(_ tab: AppTab) -> some View {
        let isOn = tab == selected
        return Button {
            onSelect(tab)
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    if isOn {
                        orbBlock(tab)
                            .matchedGeometryEffect(id: "fruit", in: fruit)
                    }
                    Image(isOn ? tab.activeIcon : tab.icon)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                }
                .frame(width: 48, height: 48)
                .offset(y: isOn ? -14 : 0)
                Text(tab.title)
                    .font(.face(isOn ? .textBold : .textMedium, 11, relativeTo: .caption2))
                    .foregroundStyle(isOn ? tab.tint : Color.muted)
                    .fixedSize()
                    .offset(y: isOn ? -8 : 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle(scale: 0.88))
        .animation(.spring(response: 0.5, dampingFraction: 0.68), value: selected)
    }

    private func orbBlock(_ tab: AppTab) -> some View {
        Circle()
            .fill(
                RadialGradient(colors: [Color.white.opacity(0.9), tab.tint, tab.tint.opacity(0.85)], center: .init(x: 0.34, y: 0.28), startRadius: 1, endRadius: 34)
            )
            .overlay { Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 0.8) }
            .overlay(alignment: .topTrailing) {
                Ellipse()
                    .fill(LinearGradient(colors: [Color(red: 0.48, green: 0.85, blue: 0.54), Color.leaf], startPoint: .top, endPoint: .bottom))
                    .frame(width: 16, height: 8)
                    .rotationEffect(.degrees(-35))
                    .offset(x: 2, y: -1)
            }
            .shadow(color: tab.tint.opacity(0.65), radius: 14, y: 6)
            .frame(width: 52, height: 52)
            .rotationEffect(.degrees(Double(tab.rawValue) * 72))
    }
}
