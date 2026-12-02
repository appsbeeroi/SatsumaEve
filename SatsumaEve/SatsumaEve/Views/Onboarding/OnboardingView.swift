import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @State private var viewModel = OnboardingViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            ScrollView {
                VStack(spacing: 22) {
                    illustrationBlock
                    textBlock
                    if viewModel.isLast {
                        namesBlock
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 20)
                .id(viewModel.index)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            actionBlock
        }
        .screenBackground(.backgroundMain)
        .onAppear(perform: viewModel.startBounce)
    }

    private var headerBlock: some View {
        HStack(alignment: .center) {
            Text("SatsumaEve")
                .font(.display(28))
                .foregroundStyle(LinearGradient(colors: [Color.cream, Color.satsuma], startPoint: .top, endPoint: .bottom))
            Spacer(minLength: 8)
            indicatorBlock
        }
        .padding(.horizontal, 22)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }

    private var indicatorBlock: some View {
        HStack(spacing: 6) {
            ForEach(viewModel.steps) { step in
                let isOn = step.id == viewModel.index
                let isDone = step.id < viewModel.index
                Button {
                    viewModel.jump(to: step.id)
                } label: {
                    Capsule()
                        .fill(isOn || isDone ? AnyShapeStyle(LinearGradient(colors: [Color.goldSoft, Color.satsuma], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.panelRaised))
                        .frame(width: isOn ? 34 : 12, height: 12)
                        .overlay(alignment: .topTrailing) {
                            if isOn {
                                Capsule()
                                    .fill(Color.leaf)
                                    .frame(width: 8, height: 4)
                                    .rotationEffect(.degrees(-30))
                                    .offset(x: -4, y: -3)
                            }
                        }
                        .shadow(color: isOn ? Color.satsuma.opacity(0.7) : .clear, radius: 6)
                }
                .buttonStyle(PressableStyle(scale: 0.85))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: viewModel.index)
    }

    @ViewBuilder
    private var illustrationBlock: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.flame.opacity(0.35), .clear], center: .center, startRadius: 10, endRadius: 170))
                .frame(width: 320, height: 320)
            switch viewModel.index {
            case 0: sleeveScene
            case 1: rimScene
            default: tallyScene
            }
        }
        .frame(height: 290)
        .padding(.top, 8)
    }

    private var sleeveScene: some View {
        VStack(spacing: 0) {
            Image(.sleeve)
                .resizable()
                .scaledToFit()
                .frame(height: 96)
                .offset(x: viewModel.isBouncing ? 46 : -46)
            Image(.fruitSatsuma)
                .resizable()
                .frame(width: 44, height: 44)
                .offset(x: viewModel.isBouncing ? 40 : -40, y: viewModel.isBouncing ? 34 : 6)
                .rotationEffect(.degrees(viewModel.isBouncing ? 30 : -30))
            Image(.bowlSmall)
                .resizable()
                .scaledToFit()
                .frame(width: 200)
                .padding(.top, 18)
        }
    }

    private var rimScene: some View {
        VStack(spacing: 10) {
            Image(.sceneEve)
                .resizable()
                .scaledToFit()
                .frame(width: 230)
                .scaleEffect(viewModel.isBouncing ? 1.03 : 0.98)
            HStack(spacing: 6) {
                Image(.fruitSatsumaPlain).resizable().frame(width: 26, height: 26)
                Image(.fruitSatsumaPlain).resizable().frame(width: 26, height: 26).opacity(0.4)
                Text("Gutter")
                    .eyebrow(.flame)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.cellar.opacity(0.7)))
        }
    }

    private var tallyScene: some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { index in
                    Image(.starGold)
                        .resizable()
                        .frame(width: 54, height: 54)
                        .rotationEffect(.degrees(viewModel.isBouncing ? Double(index - 1) * 8 : Double(1 - index) * 8))
                        .offset(y: index == 1 ? -12 : 0)
                }
            }
            Image(.tag)
                .resizable()
                .scaledToFit()
                .frame(width: 220)
                .overlay {
                    Text(viewModel.tableName.isEmpty ? "Your table" : viewModel.tableName)
                        .font(.face(.displayBold, 19, relativeTo: .headline))
                        .foregroundStyle(Color.wine)
                        .multilineTextAlignment(.center)
                        .padding(.leading, 46)
                        .padding(.trailing, 20)
                }
                .rotationEffect(.degrees(-4))
        }
    }

    private var textBlock: some View {
        VStack(spacing: 10) {
            Text(viewModel.step.eyebrow)
                .eyebrow(.satsuma)
                .wrapping()
            Text(viewModel.step.title)
                .font(.display(30))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(viewModel.step.message)
                .font(.copy(16))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
        }
    }

    private var namesBlock: some View {
        VStack(spacing: 14) {
            PeelField(label: "Table name", prompt: "Name your table", text: $viewModel.tableName)
            PeelField(label: "Host name", prompt: "Your name", text: $viewModel.hostName)
        }
        .padding(18)
        .plate(radius: 28)
    }

    private var actionBlock: some View {
        VStack(spacing: 10) {
            if let line = viewModel.missingLine {
                Text(line)
                    .font(.label(13))
                    .foregroundStyle(Color.goldSoft)
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
            HStack(spacing: 10) {
                if viewModel.index > 0 {
                    Button(action: viewModel.back) {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(OrbButtonStyle(size: 54))
                    .transition(.scale.combined(with: .opacity))
                }
                Button(viewModel.buttonTitle) {
                    hideKeyboard()
                    viewModel.next(onFinish: onFinish)
                }
                .buttonStyle(PeelButtonStyle())
                .disabled(!viewModel.canContinue)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.index)
    }
}
