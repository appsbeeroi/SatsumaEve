import SwiftUI

struct SideboardView: View {
    @State private var viewModel = SideboardViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            ScrollView {
                VStack(spacing: 22) {
                    summaryBlock
                    pagerBlock
                    chainBlock
                    if let scene = viewModel.selectedScene {
                        sceneBowlsBlock(scene)
                    }
                    houseBlock
                    foldedBlock
                }
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.brief, onDismiss: viewModel.briefDismissed) { target in
            PourBriefView(
                viewModel: PourBriefViewModel(layoutID: target.id),
                onEdit: viewModel.editFromBrief,
                onFold: viewModel.fold
            )
        }
        .sheet(item: $viewModel.editor) { editor in
            HouseBowlEditorView(viewModel: editor)
        }
        .sheet(item: $viewModel.scenePlate) { scene in
            ScenePlateView(viewModel: ScenePlateViewModel(scene: scene), onPour: viewModel.pourFromPlate)
        }
    }

    private var headerBlock: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Sideboard") {
            HStack(spacing: 6) {
                Image(.starGold).resizable().frame(width: 22, height: 22)
                Text(viewModel.starsLine)
                    .font(.number(18))
                    .foregroundStyle(Color.gold)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.cellar.opacity(0.55)))
            .overlay(Capsule().strokeBorder(Color.gold.opacity(0.3), lineWidth: 0.8))
        }
    }

    private var summaryBlock: some View {
        HStack(spacing: 8) {
            StatBadge(title: "Scenes", value: viewModel.scenesLine, tint: .satsuma)
            StatBadge(title: "Sealed", value: viewModel.sealedLine, tint: .leaf)
            StatBadge(title: "House", value: "\(viewModel.houseBowls.count + viewModel.foldedBowls.count)", tint: .goldSoft)
        }
        .padding(.horizontal, 20)
    }

    private var pagerBlock: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 12) {
                ForEach(viewModel.scenes) { scene in
                    sceneCard(scene)
                        .containerRelativeFrame(.horizontal) { length, _ in length * 0.86 }
                        .id(scene.id)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $viewModel.selectedSceneID)
        .scrollClipDisabled()
        .scrollIndicators(.hidden)
    }

    private func sceneCard(_ scene: PourScene) -> some View {
        let unlocked = viewModel.isUnlocked(scene)
        let selected = viewModel.selectedScene?.id == scene.id
        return Button {
            selected ? viewModel.openPlate(scene) : viewModel.select(scene)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        if viewModel.isPinned(scene) {
                            TagBadge(title: "Pinned", tint: .satsuma)
                        }
                        if viewModel.isTonight(scene) {
                            TagBadge(title: "Tonight", tint: .gold)
                        }
                        if !unlocked {
                            TagBadge(title: "Wrapped", tint: .cellar, ink: .goldSoft)
                        }
                    }
                    Spacer(minLength: 0)
                    Button {
                        viewModel.togglePin(scene)
                    } label: {
                        Image(systemName: viewModel.isPinned(scene) ? "pin.fill" : "pin")
                    }
                    .buttonStyle(OrbButtonStyle(tint: .satsuma, size: 38, filled: viewModel.isPinned(scene)))
                }
                Image(scene.bowl.scene)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .saturation(unlocked ? 1 : 0.1)
                    .opacity(unlocked ? 1 : 0.55)
                    .shadow(color: scene.bowl.tint.opacity(unlocked ? 0.45 : 0), radius: 20)
                    .padding(.vertical, 6)
                Text(scene.title)
                    .font(.display(26))
                    .foregroundStyle(Color.cream)
                    .wrapping()
                Text(unlocked ? scene.subtitle : viewModel.lockLine(scene))
                    .font(.copy(13))
                    .foregroundStyle(unlocked ? Color.creamDim : Color.goldSoft)
                    .multilineTextAlignment(.leading)
                    .wrapping()
                    .padding(.top, 2)
                HStack(spacing: 10) {
                    StarRow(earned: min(3, viewModel.stars(scene) / 6), size: 16, spacing: 1)
                    Text("\(viewModel.stars(scene))/\(viewModel.maxStars(scene)) stars")
                        .font(.label(13))
                        .foregroundStyle(Color.goldSoft)
                    Spacer(minLength: 0)
                    Text(selected ? "Open the plate" : "Show bowls")
                        .font(.label(12))
                        .foregroundStyle(scene.bowl.tint)
                }
                .padding(.top, 12)
                progressBar(Double(viewModel.stars(scene)) / Double(max(1, viewModel.maxStars(scene))), tint: scene.bowl.tint)
                    .padding(.top, 8)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .plate(radius: 30, tint: selected ? .panelRaised : .panel, glow: selected ? scene.bowl.tint : nil)
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .strokeBorder(scene.bowl.tint.opacity(0.5), lineWidth: 1.2)
                }
            }
            .scaleEffect(selected ? 1 : 0.95)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
        .padding(.vertical, 10)
    }

    private func progressBar(_ value: Double, tint: Color) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.cellar.opacity(0.6))
                Capsule()
                    .fill(LinearGradient(colors: [Color.goldSoft, tint], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(8, proxy.size.width * value))
            }
        }
        .frame(height: 6)
    }

    private var chainBlock: some View {
        HStack(spacing: 0) {
            ForEach(Array(viewModel.chainScenes.enumerated()), id: \.element.id) { index, scene in
                let unlocked = viewModel.isUnlocked(scene)
                let selected = viewModel.selectedScene?.id == scene.id
                Button {
                    viewModel.select(scene)
                } label: {
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(unlocked ? AnyShapeStyle(LinearGradient(colors: [scene.bowl.tint, scene.bowl.tint.opacity(0.6)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.7)))
                                .overlay { Circle().strokeBorder(Color.cream.opacity(selected ? 0.7 : 0.15), lineWidth: selected ? 2 : 0.8) }
                            Image(systemName: unlocked ? "checkmark" : "lock.fill")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(unlocked ? Color.cellar : Color.muted)
                                .opacity(unlocked && viewModel.stars(scene) == 0 ? 0 : 1)
                        }
                        .frame(width: selected ? 30 : 24, height: selected ? 30 : 24)
                        Text(scene.title)
                            .font(.label(11))
                            .foregroundStyle(selected ? Color.cream : Color.creamDim)
                    }
                }
                .buttonStyle(PressableStyle(scale: 0.9))
                if index < viewModel.chainScenes.count - 1 {
                    Capsule()
                        .fill(viewModel.isUnlocked(viewModel.chainScenes[index + 1]) ? Color.gold.opacity(0.6) : Color.cream.opacity(0.1))
                        .frame(height: 2)
                        .padding(.bottom, 18)
                        .padding(.horizontal, 6)
                }
            }
        }
        .padding(.horizontal, 34)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: viewModel.selectedSceneID)
    }

    private func sceneBowlsBlock(_ scene: PourScene) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Bowls in \(scene.title)", line: "Each bowl needs a star before the next scene opens") {
                Button("Plate") { viewModel.openPlate(scene) }
                    .buttonStyle(RindButtonStyle(tint: scene.bowl.tint, compact: true))
            }
            if viewModel.isUnlocked(scene) {
                ForEach(Array(scene.layouts.enumerated()), id: \.element.id) { index, layout in
                    bowlRow(layout, number: index + 1, scene: scene)
                }
            } else {
                EmptyState(illustration: .emptySideboard, title: "\(scene.title) is still wrapped", message: viewModel.lockLine(scene))
                    .plate(radius: 28)
            }
        }
        .padding(.horizontal, 20)
        .id(scene.id)
        .transition(.opacity)
    }

    private func bowlRow(_ layout: BowlLayout, number: Int, scene: PourScene?) -> some View {
        Button {
            viewModel.open(layout, in: scene)
        } label: {
            HStack(spacing: 14) {
                medallion(layout, number: number)
                VStack(alignment: .leading, spacing: 4) {
                    Text(layout.title)
                        .font(.face(.textBold, 17, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                    Text(layout.conditionLine)
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                    Text(viewModel.attemptsLine(layout))
                        .font(.label(11))
                        .foregroundStyle(Color.muted)
                        .wrapping()
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 8) {
                    StarRow(earned: viewModel.bestStars(layout), size: 15, spacing: 1)
                    if viewModel.openPourID == layout.id {
                        TagBadge(title: "On the table", tint: .satsuma)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .plate(radius: 24, glow: viewModel.openPourID == layout.id ? .satsuma : nil)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }

    private func medallion(_ layout: BowlLayout, number: Int) -> some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [layout.bowl.tint, layout.bowl.tint.opacity(0.55)], startPoint: .top, endPoint: .bottom))
                .overlay { Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 0.8) }
            if viewModel.bestStars(layout) == 3 {
                Image(.waxSeal).resizable().padding(2)
            } else {
                Text("\(number)")
                    .font(.number(20))
                    .foregroundStyle(Color.cellar)
            }
        }
        .frame(width: 46, height: 46)
        .shadow(color: layout.bowl.tint.opacity(0.35), radius: 8, y: 3)
    }

    private var houseBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "House bowls", line: "Your own norm, clock and sleeve. They keep stars of their own.", tint: .satsuma) {
                Button(action: viewModel.newHouseBowl) {
                    Image(systemName: "plus")
                }
                .buttonStyle(OrbButtonStyle(tint: .satsuma, size: 40, filled: true))
            }
            if viewModel.houseBowls.isEmpty {
                VStack(spacing: 4) {
                    EmptyState(illustration: .emptyHouse, title: "No house bowls yet", message: "Set a bowl for the way your family pours. Pick the size, the norm and every piece in the sleeve.")
                    Button("Set a house bowl", action: viewModel.newHouseBowl)
                        .buttonStyle(PeelButtonStyle())
                        .padding(.horizontal, 24)
                        .padding(.bottom, 20)
                }
                .plate(radius: 28)
            } else {
                ForEach(Array(viewModel.houseBowls.enumerated()), id: \.element.id) { index, layout in
                    VStack(spacing: 8) {
                        bowlRow(layout, number: index + 1, scene: nil)
                        HStack(spacing: 8) {
                            Button("Edit") { viewModel.edit(layout) }
                                .buttonStyle(RindButtonStyle(tint: .cream, compact: true))
                            Button("Fold away") { viewModel.fold(layout) }
                                .buttonStyle(RindButtonStyle(tint: .goldSoft, compact: true))
                            Spacer(minLength: 0)
                            Button("Break") { viewModel.askDelete(layout) }
                                .buttonStyle(RindButtonStyle(tint: .flame, compact: true))
                        }
                        .padding(.horizontal, 6)
                    }
                    .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .move(edge: .trailing).combined(with: .opacity)))
                }
            }
        }
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private var foldedBlock: some View {
        if !viewModel.foldedBowls.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Button(action: viewModel.toggleFolded) {
                    HStack(spacing: 10) {
                        Image(.tag).resizable().scaledToFit().frame(width: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Folded bowls")
                                .font(.face(.displayBold, 18, relativeTo: .headline))
                                .foregroundStyle(Color.cream)
                            Text(viewModel.foldedBowls.count == 1 ? "1 bowl is put away" : "\(viewModel.foldedBowls.count) bowls are put away")
                                .font(.copy(13))
                                .foregroundStyle(Color.creamDim)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.goldSoft)
                            .rotationEffect(.degrees(viewModel.showsFolded ? 180 : 0))
                    }
                    .padding(16)
                    .plate(radius: 24)
                }
                .buttonStyle(PressableStyle(scale: 0.98))
                if viewModel.showsFolded {
                    ForEach(viewModel.foldedBowls) { layout in
                        HStack(spacing: 12) {
                            Image(layout.bowl.back).resizable().scaledToFit().frame(width: 44).opacity(0.7)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(layout.title)
                                    .font(.label(15))
                                    .foregroundStyle(Color.creamDim)
                                    .wrapping()
                                Text(layout.conditionLine)
                                    .font(.copy(12))
                                    .foregroundStyle(Color.muted)
                                    .wrapping()
                            }
                            Spacer(minLength: 0)
                            Button("Unfold") { viewModel.unfold(layout) }
                                .buttonStyle(RindButtonStyle(tint: .leaf, compact: true))
                            Button {
                                viewModel.askDelete(layout)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(OrbButtonStyle(tint: .flame, size: 36))
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.cream.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [4, 5])))
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}
