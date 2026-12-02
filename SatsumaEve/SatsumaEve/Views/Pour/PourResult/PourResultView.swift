import SwiftUI

struct PourResultView: View {
    @Bindable var viewModel: PourResultViewModel
    let onAgain: () -> Void
    let onNext: () -> Void
    let onBack: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.cellar.opacity(0.78)
                .background(.ultraThinMaterial.opacity(0.4))
                .ignoresSafeArea()
                .onTapGesture { hideKeyboard() }
            ScrollView {
                cardBlock
                    .padding(.horizontal, 22)
                    .padding(.vertical, 40)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.74)) { appeared = true }
            viewModel.reveal()
        }
    }

    private var cardBlock: some View {
        VStack(spacing: 18) {
            emblemBlock
            textBlock
            statsBlock
            if viewModel.isSealed {
                PeelField(label: "A line for the guests", prompt: "Write a line for the guests", text: $viewModel.guestLine, multiline: true)
            }
            actionsBlock
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 24)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 34, bottomLeadingRadius: 64, bottomTrailingRadius: 64, topTrailingRadius: 34, style: .continuous)
                .fill(LinearGradient(colors: [Color.panelRaised, Color.panel, Color.wine], startPoint: .top, endPoint: .bottom))
                .overlay {
                    UnevenRoundedRectangle(topLeadingRadius: 34, bottomLeadingRadius: 64, bottomTrailingRadius: 64, topTrailingRadius: 34, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [accent.opacity(0.6), Color.cream.opacity(0.04)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                }
                .shadow(color: accent.opacity(0.35), radius: 30, y: 16)
        }
        .scaleEffect(appeared ? 1 : 0.86, anchor: .bottom)
        .opacity(appeared ? 1 : 0)
    }

    private var accent: Color {
        viewModel.isSealed ? .satsuma : .flame
    }

    private var emblemBlock: some View {
        VStack(spacing: 10) {
            Image(viewModel.isSealed ? viewModel.summary.layout.bowl.scene : .waxSeal)
                .resizable()
                .scaledToFit()
                .frame(height: viewModel.isSealed ? 110 : 72)
                .shadow(color: accent.opacity(0.5), radius: 18)
            if viewModel.isSealed {
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(index < viewModel.shownStars ? .starGold : .starEmpty)
                            .resizable()
                            .frame(width: index == 1 ? 50 : 42, height: index == 1 ? 50 : 42)
                            .scaleEffect(index < viewModel.shownStars ? 1 : 0.8)
                            .rotationEffect(.degrees(index < viewModel.shownStars ? 0 : -25))
                            .offset(y: index == 1 ? -6 : 0)
                    }
                }
            }
        }
    }

    private var textBlock: some View {
        VStack(spacing: 8) {
            Text(viewModel.summary.layout.title)
                .eyebrow(accent)
                .wrapping()
            Text(viewModel.title)
                .font(.display(28))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(viewModel.reason)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(viewModel.starLine)
                .font(.label(14))
                .foregroundStyle(Color.goldSoft)
                .multilineTextAlignment(.center)
                .wrapping()
            if viewModel.summary.isNewBest {
                Text("A new best for this bowl")
                    .font(.face(.textBold, 13, relativeTo: .caption))
                    .foregroundStyle(Color.cellar)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.gold))
            }
            if let unlock = viewModel.unlockLine {
                HStack(spacing: 8) {
                    Image(.sparkle).resizable().frame(width: 20, height: 20)
                    Text(unlock)
                        .font(.label(14))
                        .foregroundStyle(Color.leaf)
                        .wrapping()
                }
            }
        }
    }

    private var statsBlock: some View {
        HStack(spacing: 8) {
            StatBadge(title: "In bowl", value: "\(viewModel.summary.landed)/\(viewModel.summary.layout.norm)", tint: .satsuma)
            StatBadge(title: "Spilled", value: "\(viewModel.summary.spilled)", alert: viewModel.summary.spilled > viewModel.summary.layout.spillLimit)
            StatBadge(title: "Left", value: "\(viewModel.summary.secondsLeft)s", tint: .goldSoft)
        }
    }

    private var actionsBlock: some View {
        VStack(spacing: 10) {
            Button(viewModel.isSealed ? viewModel.nextTitle : "Pour again") {
                viewModel.keepLine()
                viewModel.isSealed ? onNext() : onAgain()
            }
            .buttonStyle(PeelButtonStyle())
            HStack(spacing: 10) {
                Button(viewModel.isSealed ? "Pour again" : viewModel.nextTitle) {
                    viewModel.keepLine()
                    viewModel.isSealed ? onAgain() : onNext()
                }
                .buttonStyle(RindButtonStyle())
                Button("Sideboard") {
                    viewModel.keepLine()
                    onBack()
                }
                .buttonStyle(RindButtonStyle(tint: .creamDim))
            }
        }
        .padding(.top, 4)
    }
}
