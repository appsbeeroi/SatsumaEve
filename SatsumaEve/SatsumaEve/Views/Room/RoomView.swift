import SwiftUI
import StoreKit

struct RoomView: View {
    @State private var viewModel = RoomViewModel()
    @State private var tight = false
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            ScrollView {
                VStack(spacing: tight ? 16 : 24) {
                    harvestBlock
                    hostBlock
                    tonightBlock
                    bellsBlock
                    clothBlock
                    practiceBlock
                    rateBlock
                    privacyBlock
                    footerBlock
                }
                .padding(.horizontal, tight ? 14 : 20)
                .padding(.top, 4)
                .padding(.bottom, tight ? 16 : 28)
            }
            .scrollIndicators(.hidden)
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.height < 740
        } action: { value in
            tight = value
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.hostCard) { card in
            HostCardView(viewModel: card)
        }
        .sheet(item: $viewModel.practice) { practice in
            PracticeBowlView(viewModel: practice)
                .interactiveDismissDisabled()
        }
        .fullScreenCover(item: $viewModel.privacy) { privacy in
            PrivacyPolicyView(viewModel: privacy)
        }
    }

    private var headerBlock: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Room") {
            Image(.bell)
                .resizable()
                .scaledToFit()
                .frame(height: 46)
                .rotationEffect(.degrees(viewModel.house.isMuted ? 0 : -10))
                .saturation(viewModel.house.isMuted ? 0.2 : 1)
                .shadow(color: Color.gold.opacity(viewModel.house.isMuted ? 0 : 0.5), radius: 10)
                .animation(.spring(response: 0.4, dampingFraction: 0.5), value: viewModel.house.isMuted)
        }
    }

    private var hostBlock: some View {
        Button(action: viewModel.openHostCard) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Host card")
                            .eyebrow(.gold)
                        Text(viewModel.house.tableName.isEmpty ? "Your table" : viewModel.house.tableName)
                            .font(.display(24))
                            .foregroundStyle(Color.cream)
                            .multilineTextAlignment(.leading)
                            .wrapping()
                        Text("Hosted by \(viewModel.house.hostName.isEmpty ? "the host" : viewModel.house.hostName)")
                            .font(.label(14))
                            .foregroundStyle(Color.goldSoft)
                            .wrapping()
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.cellar)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.gold))
                }
                if !viewModel.house.midnightLine.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image(.sparkle).resizable().frame(width: 14, height: 14).padding(.top, 2)
                        Text(viewModel.house.midnightLine)
                            .font(.face(.textMedium, 14, relativeTo: .footnote))
                            .italic()
                            .foregroundStyle(Color.creamDim)
                            .multilineTextAlignment(.leading)
                            .wrapping()
                    }
                }
            }
            .padding(.horizontal, tight ? 18 : 30)
            .padding(.vertical, tight ? 16 : 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(LinearGradient(colors: [Color.panelRaised, Color.wine], startPoint: .topLeading, endPoint: .bottomTrailing))
                    FrostThread(radius: 24)
                        .padding(7)
                        .opacity(0.6)
                }
                .shadow(color: Color.gold.opacity(0.2), radius: 18, y: 10)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }

    private var tonightBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Tonight's bowl", line: viewModel.tonightLine, tint: .gold)
            HStack(spacing: 8) {
                tonightCard(nil)
                ForEach(viewModel.scenes) { scene in
                    tonightCard(scene)
                }
            }
            if viewModel.tonightScene != nil {
                Button("Pour tonight's bowl", action: viewModel.pourTonight)
                    .buttonStyle(PeelButtonStyle())
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: viewModel.house.tonightSceneID)
    }

    private func tonightCard(_ scene: PourScene?) -> some View {
        let isOn = viewModel.house.tonightSceneID == scene?.id
        let unlocked = scene.map(viewModel.isUnlocked) ?? true
        return Button {
            viewModel.chooseTonight(scene)
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    if let scene {
                        Image(scene.bowl.scene)
                            .resizable()
                            .scaledToFit()
                            .saturation(unlocked ? 1 : 0)
                            .opacity(unlocked ? 1 : 0.45)
                        if !unlocked {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.goldSoft)
                        }
                    } else {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                    }
                }
                .frame(height: 44)
                Text(scene?.title ?? "Last poured")
                    .font(.face(isOn ? .textBold : .textMedium, 12, relativeTo: .caption))
                    .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [Color.goldSoft, Color.gold], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.5)))
                    .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.cream.opacity(isOn ? 0.35 : 0.08), lineWidth: 0.8) }
                    .shadow(color: isOn ? Color.gold.opacity(0.4) : .clear, radius: 10, y: 4)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var bellsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Bells", line: viewModel.bellsLine, tint: .satsuma)
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(.bell)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 34)
                        .saturation(viewModel.house.isMuted ? 0 : 1)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Every bell")
                            .font(.label(16))
                            .foregroundStyle(Color.cream)
                        Text(viewModel.house.isMuted ? "Hushed. Previews still play." : "Ringing at the table")
                            .font(.copy(12))
                            .foregroundStyle(Color.creamDim)
                            .wrapping()
                    }
                    Spacer(minLength: 0)
                    PeelToggle(isOn: !viewModel.house.isMuted, tint: .satsuma, action: viewModel.toggleMute)
                }
                .padding(.bottom, 14)
                ForEach(viewModel.bells) { cue in
                    Hairline()
                    bellRow(cue)
                        .padding(.vertical, 12)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 4)
            .plate(radius: 26)
        }
    }

    private func bellRow(_ cue: SoundCue) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.preview(cue)
            } label: {
                Image(systemName: "play.fill")
            }
            .buttonStyle(OrbButtonStyle(tint: .goldSoft, size: 36))
            VStack(alignment: .leading, spacing: 2) {
                Text(cue.title)
                    .font(.label(15))
                    .foregroundStyle(Color.cream)
                Text(cue.line)
                    .font(.copy(12))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
            Spacer(minLength: 0)
            PeelToggle(isOn: viewModel.isRinging(cue), tint: .goldSoft) { viewModel.toggle(cue) }
        }
        .opacity(viewModel.house.isMuted ? 0.5 : 1)
    }

    private var clothBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Cloth", line: viewModel.house.cloth.line, tint: .frost)
            HStack(spacing: 8) {
                ForEach(ClothStyle.allCases) { cloth in
                    clothCard(cloth)
                }
            }
        }
    }

    private func clothCard(_ cloth: ClothStyle) -> some View {
        let isOn = viewModel.house.cloth == cloth
        return Button {
            viewModel.chooseCloth(cloth)
        } label: {
            VStack(spacing: 8) {
                PourStage(bowl: .eve, bodies: [], spills: [], cloth: cloth)
                    .aspectRatio(PourWorld.size.width / PourWorld.size.height, contentMode: .fit)
                    .allowsHitTesting(false)
                Text(cloth.title)
                    .font(.face(isOn ? .textBold : .textMedium, 13, relativeTo: .caption))
                    .foregroundStyle(isOn ? Color.cream : Color.creamDim)
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
            .padding(8)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.cellar.opacity(isOn ? 0.7 : 0.45))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(isOn ? Color.frost.opacity(0.8) : Color.cream.opacity(0.08), lineWidth: isOn ? 1.6 : 0.8)
                    }
                    .shadow(color: isOn ? Color.frost.opacity(0.3) : .clear, radius: 10)
            }
            .scaleEffect(isOn ? 1 : 0.97)
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var practiceBlock: some View {
        Button(action: viewModel.openPractice) {
            HStack(spacing: 14) {
                ZStack {
                    Image(BowlSize.eve.back).resizable().scaledToFit()
                    Image(FruitKind.satsuma.image)
                        .resizable()
                        .frame(width: 30, height: 30)
                        .offset(y: -10)
                    Image(BowlSize.eve.front).resizable().scaledToFit()
                }
                .frame(width: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Practice bowl")
                        .font(.face(.displayBold, 19, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                    Text("Drop single pieces with no clock and no stars, and see which ones stay.")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.leaf)
            }
            .padding(16)
            .plate(radius: 26, glow: .leaf)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }

    private var harvestBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Harvest of stars", line: viewModel.harvestHint, tint: .satsuma)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.panelRaised)
                    Capsule()
                        .fill(LinearGradient(colors: [Color.goldSoft, Color.satsuma], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width * viewModel.harvestProgress)
                        .shadow(color: Color.satsuma.opacity(0.6), radius: 6)
                }
            }
            .frame(height: 10)
            Text(viewModel.harvestLine)
                .font(.label(16))
                .foregroundStyle(Color.cream)
                .monospacedDigit()
            if !viewModel.recentBowls.isEmpty {
                Text("Last kept: " + viewModel.recentBowls.joined(separator: " · "))
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
        }
        .padding(16)
        .plate(radius: 26, glow: .satsuma)
    }

    private var rateBlock: some View {
        Button {
            viewModel.noteRate()
            requestReview()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "star.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.gold)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.gold.opacity(0.15)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Rate SatsumaEve")
                        .font(.label(17))
                        .foregroundStyle(Color.cream)
                    Text("Tell other hosts how the bowl felt")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.gold)
            }
            .padding(16)
            .plate(radius: 26, glow: .gold)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }

    private var footerBlock: some View {
        VStack(spacing: 4) {
            Text(viewModel.versionText)
                .eyebrow()
            Text(viewModel.footerNote)
                .font(.copy(12))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private var privacyBlock: some View {
        Button(action: viewModel.openPrivacy) {
            HStack(spacing: 14) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.cellar)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(LinearGradient(colors: [Color.frost, Color.frost.opacity(0.6)], startPoint: .top, endPoint: .bottom)))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Privacy Policy")
                        .font(.face(.textBold, 17, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                    Text("Everything you pour stays on this phone")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.frost)
            }
            .padding(16)
            .plate(radius: 26)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }
}
