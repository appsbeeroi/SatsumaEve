import SwiftUI

struct LaunchView: View {
    @State private var viewModel = LaunchViewModel()

    var body: some View {
        ZStack {
            switch viewModel.stage {
            case .intro:
                intro
                    .transition(.asymmetric(insertion: .opacity, removal: .opacity.combined(with: .scale(scale: 1.08))))
            case .onboarding:
                OnboardingView(onFinish: viewModel.finishOnboarding)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.96)), removal: .opacity))
            case .main:
                MainTabView()
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .background(Color.cellar.ignoresSafeArea())
    }

    private var intro: some View {
        GeometryReader { proxy in
            ZStack {
                fallingBlock(in: proxy.size)
                VStack(spacing: 0) {
                    brandBlock
                    Spacer(minLength: 0)
                    footerBlock
                }
                .padding(.horizontal, 24)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .screenBackground(.backgroundLaunch)
        .contentShape(Rectangle())
        .onTapGesture(perform: viewModel.skip)
        .onAppear(perform: viewModel.start)
    }

    private var brandBlock: some View {
        VStack(spacing: 12) {
            Text("SatsumaEve")
                .font(.display(54))
                .foregroundStyle(
                    LinearGradient(colors: [Color.cream, Color.goldSoft, Color.satsuma], startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color.flame.opacity(0.55), radius: 24)
                .scaleEffect(viewModel.isTitleShown ? 1 : 0.86)
                .opacity(viewModel.isTitleShown ? 1 : 0)
                .wrapping()
            Text(viewModel.greeting)
                .font(.face(.displaySemi, 18, relativeTo: .headline))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
                .opacity(viewModel.isLineShown ? 1 : 0)
                .offset(y: viewModel.isLineShown ? 0 : 10)
        }
        .padding(.top, 96)
    }

    private func fallingBlock(in size: CGSize) -> some View {
        let rim = size.height * 0.64
        let center = size.width / 2
        return ZStack {
            ForEach(viewModel.pieces) { piece in
                let isDropping = viewModel.dropping.contains(piece.id)
                Image(piece.kind.image)
                    .resizable()
                    .frame(width: piece.kind == .orange ? 44 : 38, height: piece.kind == .orange ? 44 : 38)
                    .rotationEffect(.degrees(isDropping ? piece.spin : 0))
                    .position(x: center + piece.lane * size.width * 0.22, y: isDropping ? rim - 30 : -40)
                    .opacity(isDropping ? 0 : 1)
                    .scaleEffect(isDropping ? 0.7 : 1)
            }
        }
        .allowsHitTesting(false)
    }

    private var footerBlock: some View {
        VStack(spacing: 14) {
            if let line = viewModel.openPourLine {
                openPourBlock(line)
            }
            fillMeterBlock
            Text("Tap anywhere to take a seat at the table")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim.opacity(0.8))
                .multilineTextAlignment(.center)
                .wrapping()
        }
        .padding(.bottom, 54)
    }

    private func openPourBlock(_ line: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(.candle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 40)
                Text(line)
                    .font(.label(14))
                    .foregroundStyle(Color.cream)
                    .wrapping()
            }
            Button("Continue the pour", action: viewModel.continuePour)
                .buttonStyle(PeelButtonStyle())
        }
        .padding(16)
        .plate(radius: 26, glow: .satsuma)
        .opacity(viewModel.isLineShown ? 1 : 0)
    }

    private var fillMeterBlock: some View {
        VStack(spacing: 8) {
            HStack(spacing: 5) {
                ForEach(0..<viewModel.target, id: \.self) { index in
                    Capsule()
                        .fill(index < viewModel.filled ? AnyShapeStyle(LinearGradient(colors: [Color.goldSoft, Color.satsuma], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.panelRaised.opacity(0.8)))
                        .frame(height: 6)
                        .shadow(color: index < viewModel.filled ? Color.satsuma.opacity(0.7) : .clear, radius: 5)
                }
            }
            Text(viewModel.fillLine)
                .font(.face(.textSemi, 13, relativeTo: .caption))
                .foregroundStyle(Color.goldSoft)
                .contentTransition(.numericText())
                .wrapping()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .plate(radius: 22, tint: .cellar)
        .opacity(viewModel.isLineShown ? 1 : 0)
    }
}
