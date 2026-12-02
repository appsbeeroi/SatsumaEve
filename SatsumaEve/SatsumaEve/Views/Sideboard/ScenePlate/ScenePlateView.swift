import SwiftUI

struct ScenePlateView: View {
    @State var viewModel: ScenePlateViewModel
    let onPour: (BowlLayout) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Scene plate", title: viewModel.scene.title, tint: viewModel.scene.bowl.tint, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    artBlock
                    statsBlock
                    markBlock
                    bowlsBlock
                    actionBlock
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .wineSheet()
    }

    private var artBlock: some View {
        VStack(spacing: 12) {
            Image(viewModel.scene.bowl.scene)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 190)
                .saturation(viewModel.isUnlocked ? 1 : 0.15)
                .opacity(viewModel.isUnlocked ? 1 : 0.6)
                .shadow(color: viewModel.scene.bowl.tint.opacity(0.4), radius: 22)
            Text(viewModel.scene.subtitle)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
            if !viewModel.isUnlocked {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.gold)
                    Text(viewModel.lockLine)
                        .font(.label(13))
                        .foregroundStyle(Color.goldSoft)
                        .wrapping()
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.cellar.opacity(0.55)))
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statsBlock: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                StatBadge(title: "Stars", value: viewModel.starsLine, tint: .gold)
                StatBadge(title: "Seals", value: "\(viewModel.seals)", tint: .leaf)
                StatBadge(title: "Kept", value: "\(viewModel.nightsKept)", tint: .satsuma)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.cellar.opacity(0.6))
                    Capsule()
                        .fill(LinearGradient(colors: [Color.goldSoft, viewModel.scene.bowl.tint], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, proxy.size.width * viewModel.progress))
                }
            }
            .frame(height: 8)
            Text("\(viewModel.attempts == 1 ? "1 attempt" : "\(viewModel.attempts) attempts") poured in this scene")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .frame(maxWidth: .infinity, alignment: .leading)
                .wrapping()
        }
        .padding(18)
        .plate(radius: 26)
    }

    private var markBlock: some View {
        VStack(spacing: 0) {
            markRow(
                title: "Pin to the top",
                line: "A pinned scene stands first on the sideboard",
                isOn: viewModel.isPinned,
                tint: .satsuma,
                action: viewModel.togglePin
            )
            Hairline().padding(.vertical, 12)
            markRow(
                title: "Tonight's bowl",
                line: "Launch opens straight onto this scene",
                isOn: viewModel.isTonight,
                tint: .gold,
                action: viewModel.toggleTonight
            )
            .disabled(!viewModel.isUnlocked)
            .opacity(viewModel.isUnlocked ? 1 : 0.45)
        }
        .padding(18)
        .plate(radius: 26)
    }

    private func markRow(title: String, line: String, isOn: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.label(16))
                    .foregroundStyle(Color.cream)
                    .wrapping()
                Text(line)
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
            Spacer(minLength: 0)
            PeelToggle(isOn: isOn, tint: tint, action: action)
        }
    }

    private var bowlsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Six bowls")
                .eyebrow(.goldSoft)
            ForEach(Array(viewModel.scene.layouts.enumerated()), id: \.element.id) { index, layout in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(.number(16))
                        .foregroundStyle(Color.cellar)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(viewModel.scene.bowl.tint))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(layout.title)
                            .font(.label(15))
                            .foregroundStyle(Color.cream)
                            .wrapping()
                        Text(viewModel.detail(layout))
                            .font(.copy(12))
                            .foregroundStyle(Color.creamDim)
                            .wrapping()
                    }
                    Spacer(minLength: 0)
                    StarRow(earned: viewModel.stars(layout), size: 14, spacing: 1)
                }
                if index < viewModel.scene.layouts.count - 1 {
                    Hairline()
                }
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    @ViewBuilder
    private var actionBlock: some View {
        if viewModel.isUnlocked {
            Button(viewModel.pourTitle) {
                dismiss()
                onPour(viewModel.isComplete ? viewModel.scene.layouts[0] : viewModel.firstUnfinished)
            }
            .buttonStyle(PeelButtonStyle())
        }
    }
}
