import SwiftUI

struct PourView: View {
    @State private var viewModel = PourViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            statsBlock
            ribbonBlock
            stageBlock
            controlsBlock
        }
        .overlay {
            if let result = viewModel.result {
                PourResultView(
                    viewModel: result,
                    onAgain: viewModel.pourAgain,
                    onNext: viewModel.nextBowl,
                    onBack: viewModel.backToSideboard
                )
                .transition(.opacity)
                .zIndex(5)
            }
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.pieceTarget) { target in
            pieceSheet(target)
                .presentationDetents([.medium, .large])
        }
        .onAppear(perform: viewModel.appear)
        .onDisappear(perform: viewModel.disappear)
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { viewModel.persist() }
        }
    }

    private var headerBlock: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: viewModel.layout.title) {
            VStack(alignment: .trailing, spacing: 4) {
                StarRow(earned: viewModel.bestStars, size: 20)
                Text("Best")
                    .eyebrow()
            }
        }
    }

    private var statsBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                StatBadge(title: "In bowl", value: viewModel.landedLine, tint: .satsuma)
                StatBadge(title: "Spilled", value: viewModel.spillLine, alert: viewModel.isSpillTight)
                StatBadge(title: "Clock", value: viewModel.clockLine, tint: .goldSoft, alert: viewModel.isClockLow)
            }
            if let line = viewModel.midnightLine {
                HStack(spacing: 6) {
                    Image(.sparkle).resizable().frame(width: 14, height: 14)
                    Text(line)
                        .font(.face(.textMedium, 13, relativeTo: .footnote))
                        .italic()
                        .foregroundStyle(Color.goldSoft.opacity(0.9))
                        .wrapping()
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var ribbonBlock: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Text(viewModel.layout.conditionLine)
                    .font(.label(13))
                    .foregroundStyle(Color.cream)
                    .fixedSize()
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Color.panelRaised.opacity(0.8)))
                    .overlay(Capsule().strokeBorder(Color.gold.opacity(0.35), lineWidth: 0.8))
                HStack(spacing: 4) {
                    Text("Next")
                        .eyebrow(.satsuma)
                    ForEach(Array(viewModel.upcoming.enumerated()), id: \.offset) { index, kind in
                        Image(kind.plainImage)
                            .resizable()
                            .frame(width: kind == .orange ? 22 : 18, height: kind == .orange ? 22 : 18)
                            .opacity(1 - Double(index) * 0.09)
                    }
                    if viewModel.upcoming.isEmpty {
                        Text("Empty")
                            .font(.label(12))
                            .foregroundStyle(Color.muted)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.cellar.opacity(0.55)))
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
        .padding(.vertical, 10)
    }

    private var stageBlock: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width, proxy.size.height * PourWorld.size.width / PourWorld.size.height)
            let k = width / PourWorld.size.width
            PourStage(
                bowl: viewModel.layout.bowl,
                bodies: viewModel.bodies,
                spills: viewModel.spills,
                source: viewModel.phase == .finished ? nil : viewModel.source,
                sourceX: viewModel.sourceX,
                cloth: viewModel.cloth,
                candle: viewModel.candle,
                highlighted: viewModel.highlighted,
                glowsGutter: viewModel.isSpillTight
            )
            .frame(width: width, height: width * PourWorld.size.height / PourWorld.size.width)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        viewModel.touchChanged(CGPoint(x: value.location.x / k, y: value.location.y / k))
                    }
                    .onEnded { value in
                        viewModel.touchEnded(CGPoint(x: value.location.x / k, y: value.location.y / k))
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 14)
    }

    private var controlsBlock: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .top) {
                setupBlock
                    .opacity(viewModel.isLocked ? 0 : 1)
                    .offset(y: viewModel.isLocked ? 18 : 0)
                    .allowsHitTesting(!viewModel.isLocked)
                lockedBlock
                    .opacity(viewModel.isLocked ? 1 : 0)
                    .offset(y: viewModel.isLocked ? 0 : -12)
            }
            HStack(spacing: 8) {
                Button(action: viewModel.toggleCandle) {
                    HStack(spacing: 6) {
                        Image(.candle).resizable().frame(width: 14, height: 22)
                        Text(viewModel.candleTitle)
                    }
                }
                .buttonStyle(RindButtonStyle(tint: .goldSoft, compact: true))
                Button("Clear pour", action: viewModel.askClear)
                    .buttonStyle(RindButtonStyle(tint: .flame, compact: true))
                    .disabled(viewModel.bodies.isEmpty && viewModel.spills.isEmpty)
                Spacer(minLength: 0)
                Text(viewModel.sleeveLine)
                    .font(.label(12))
                    .foregroundStyle(Color.creamDim)
                    .multilineTextAlignment(.trailing)
                    .wrapping()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: viewModel.isLocked)
    }

    private var setupBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            SegmentPlate(
                options: PourSource.allCases,
                selection: Binding(get: { viewModel.source }, set: viewModel.chooseSource),
                title: \.title
            )
            SegmentPlate(
                options: ClothLean.allCases,
                selection: Binding(get: { viewModel.lean }, set: viewModel.chooseLean),
                title: \.title,
                tint: .gold
            )
            Text("\(viewModel.setupHint). Slide to aim, lift to drop. Hold a piece to open its card.")
                .font(.copy(12))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
    }

    private var lockedBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.gold)
                Text(viewModel.lockedLine)
                    .font(.label(13))
                    .foregroundStyle(Color.cream)
                    .wrapping()
                Spacer(minLength: 0)
            }
            normMeter
            Text(viewModel.meterLine)
                .font(.copy(12))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.cellar.opacity(0.55))
                .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.cream.opacity(0.06), lineWidth: 0.8) }
        }
    }

    private var normMeter: some View {
        let slots = max(viewModel.layout.norm, viewModel.landedLive)
        return HStack(spacing: 4) {
            ForEach(0..<slots, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(meterFill(index))
                    .frame(height: 10)
                    .overlay { Capsule(style: .continuous).strokeBorder(Color.cream.opacity(0.08), lineWidth: 0.6) }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: viewModel.landedLive)
    }

    private func meterFill(_ index: Int) -> AnyShapeStyle {
        if index >= viewModel.layout.norm {
            return AnyShapeStyle(LinearGradient(colors: [Color.flame, Color.cherry], startPoint: .top, endPoint: .bottom))
        }
        if index < viewModel.landedLive {
            return AnyShapeStyle(LinearGradient(colors: [Color.goldSoft, Color.satsuma], startPoint: .top, endPoint: .bottom))
        }
        return AnyShapeStyle(Color.panel.opacity(0.8))
    }

    @ViewBuilder
    private func pieceSheet(_ target: PourViewModel.PieceTarget) -> some View {
        if target.isSpill, let spill = viewModel.spill(target.id) {
            SpillCardView(
                viewModel: SpillCardViewModel(
                    kind: spill.kind,
                    sideLine: viewModel.spillSide(target.id),
                    order: (viewModel.spills.firstIndex(of: spill) ?? 0) + 1,
                    limit: viewModel.layout.spillLimit,
                    note: viewModel.notes[target.id] ?? ""
                ) { viewModel.saveNote($0, for: target.id) }
            )
        } else if let piece = viewModel.piece(target.id) {
            PieceCardView(
                viewModel: PieceCardViewModel(
                    kind: piece.kind,
                    isInBowl: viewModel.isInBowl(target.id),
                    isResting: viewModel.isResting(target.id),
                    layoutTitle: viewModel.layout.title,
                    note: viewModel.notes[target.id] ?? ""
                ) { viewModel.saveNote($0, for: target.id) }
            )
        }
    }
}
