import SwiftUI

struct PrivacyPolicyView: View {
    @State var viewModel: PrivacyPolicyViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            progressBlock
            pageBlock
        }
        .background {
            Image(.backgroundSheet)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }

    private var headerBlock: some View {
        HStack(spacing: 12) {
            Button {
                SoundBoard.shared.play(.tap)
                dismiss()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(OrbButtonStyle(size: 40))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9, weight: .bold))
                    Text(viewModel.host)
                        .eyebrow(.leaf)
                }
                .foregroundStyle(Color.leaf)
                Text("Privacy Policy")
                    .font(.display(24))
                    .foregroundStyle(Color.cream)
                    .wrapping()
            }
            Spacer(minLength: 0)
            Button(action: viewModel.reload) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(OrbButtonStyle(tint: .goldSoft, size: 40))
            .disabled(viewModel.isLoading && viewModel.failure == nil)
            .opacity(viewModel.isLoading && viewModel.failure == nil ? 0.5 : 1)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var progressBlock: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.cream.opacity(0.06))
                Capsule()
                    .fill(LinearGradient(colors: [Color.goldSoft, Color.satsuma, Color.flame], startPoint: .leading, endPoint: .trailing))
                    .frame(width: proxy.size.width * viewModel.progress)
                    .shadow(color: Color.satsuma.opacity(0.6), radius: 6)
            }
        }
        .frame(height: 3)
        .padding(.horizontal, 20)
        .opacity(viewModel.isLoading ? 1 : 0)
    }

    private var pageBlock: some View {
        ZStack {
            if let url = viewModel.url {
                PolicyWebView(
                    url: url,
                    reloadToken: viewModel.reloadToken,
                    onStart: viewModel.began,
                    onProgress: viewModel.update,
                    onFinish: viewModel.finished,
                    onFail: viewModel.failed
                )
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(Color.cream.opacity(0.1), lineWidth: 0.8)
                }
                .opacity(viewModel.failure == nil ? 1 : 0)
            }
            if viewModel.isLoading, viewModel.progress < 0.3 {
                loadingBlock
                    .transition(.opacity)
            }
            if let failure = viewModel.failure {
                failureBlock(failure)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    private var loadingBlock: some View {
        VStack(spacing: 14) {
            Image(.fruitSatsuma)
                .resizable()
                .frame(width: 58, height: 58)
                .rotationEffect(.degrees(viewModel.progress * 720))
            Text("Opening the policy")
                .font(.label(15))
                .foregroundStyle(Color.creamDim)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Color.panel.opacity(0.9)))
    }

    private func failureBlock(_ line: String) -> some View {
        VStack(spacing: 16) {
            Image(.waxSeal)
                .resizable()
                .frame(width: 74, height: 74)
                .shadow(color: Color.flame.opacity(0.5), radius: 14)
            Text("The page stayed closed")
                .font(.face(.displayBold, 22, relativeTo: .title3))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(line)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
            Button("Try again", action: viewModel.reload)
                .buttonStyle(PeelButtonStyle())
                .padding(.horizontal, 30)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(Color.panel.opacity(0.92)))
    }
}
