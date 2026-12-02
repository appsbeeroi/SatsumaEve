import SwiftUI

struct PracticeBowlView: View {
    @State var viewModel: PracticeBowlViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Practice bowl", title: "Nothing counts here", tint: .leaf, onClose: { dismiss() }) {
                Button(action: viewModel.reset) {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(OrbButtonStyle(tint: .goldSoft, size: 40))
            }
            VStack(spacing: 12) {
                pickerBlock
                verdictBlock
                stageBlock
                historyBlock
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .onAppear(perform: viewModel.start)
        .onDisappear(perform: viewModel.stop)
        .wineSheet()
    }

    private var pickerBlock: some View {
        VStack(spacing: 8) {
            SegmentPlate(options: BowlSize.allCases, selection: Binding(get: { viewModel.bowl }, set: viewModel.setBowl), title: \.shortTitle)
            HStack(spacing: 8) {
                SegmentPlate(options: FruitKind.allCases, selection: $viewModel.kind, title: \.title, tint: .flame)
                SegmentPlate(options: PourSource.allCases, selection: Binding(get: { viewModel.source }, set: viewModel.setSource), title: \.title, tint: .goldSoft)
            }
        }
    }

    private var verdictBlock: some View {
        HStack(spacing: 12) {
            if let flash = viewModel.flash {
                Image(flash.kind.image)
                    .resizable()
                    .frame(width: 34, height: 34)
                    .rotationEffect(.degrees(flash.stayed ? 0 : 40))
                Text(flash.stayed ? "This one stayed" : "This one left the rim")
                    .font(.face(.displayBold, 20, relativeTo: .title3))
                    .foregroundStyle(flash.stayed ? Color.leaf : Color.flame)
                    .wrapping()
                    .id(flash.id)
                    .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
            } else {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.goldSoft)
                Text("Tap anywhere over the table to drop one piece")
                    .font(.label(15))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 58)
        .plate(radius: 22, glow: viewModel.flash.map { $0.stayed ? Color.leaf : Color.flame })
    }

    private var stageBlock: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width, proxy.size.height * PourWorld.size.width / PourWorld.size.height)
            let k = width / PourWorld.size.width
            PourStage(
                bowl: viewModel.bowl,
                bodies: viewModel.bodies,
                spills: viewModel.spills,
                source: viewModel.source,
                sourceX: viewModel.sourceX,
                cloth: viewModel.cloth
            )
            .frame(width: width, height: width * PourWorld.size.height / PourWorld.size.width)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        viewModel.aim(value.location.x / k)
                    }
                    .onEnded { value in
                        viewModel.drop(at: value.location.x / k)
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var historyBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Last drops")
                    .eyebrow(.goldSoft)
                Spacer(minLength: 0)
                Text("\(viewModel.stayedCount) stayed · \(viewModel.leftCount) left")
                    .font(.label(12))
                    .foregroundStyle(Color.creamDim)
            }
            if viewModel.verdicts.isEmpty {
                Text("Each drop is judged when it rests or rolls off. The practice bowl never touches stars or the tally.")
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            } else {
                ChipFlow(spacing: 6) {
                    ForEach(viewModel.verdicts) { verdict in
                        HStack(spacing: 5) {
                            Image(verdict.kind.plainImage).resizable().frame(width: 16, height: 16)
                            Text(verdict.stayed ? "Stayed" : "Left")
                                .font(.label(12))
                                .foregroundStyle(verdict.stayed ? Color.leaf : Color.flame)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.cellar.opacity(0.55)))
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
        }
        .padding(16)
        .plate(radius: 22)
    }
}
