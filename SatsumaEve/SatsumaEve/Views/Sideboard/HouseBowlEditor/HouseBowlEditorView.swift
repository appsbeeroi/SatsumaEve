import SwiftUI

struct HouseBowlEditorView: View {
    enum PieceTap: Hashable, CaseIterable {
        case flip
        case remove

        var title: String {
            switch self {
            case .flip: "Tap flips"
            case .remove: "Tap removes"
            }
        }
    }

    @State var viewModel: HouseBowlEditorViewModel
    @State private var pieceTap: PieceTap = .flip
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.heading, tint: viewModel.bowl.tint, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    nameBlock
                    bowlBlock
                    numbersBlock
                    sleeveBlock
                    issuesBlock
                    saveBlock
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .bowlAlert($viewModel.alert)
        .wineSheet()
    }

    private var nameBlock: some View {
        PeelField(label: "Bowl name", prompt: "Name this bowl", text: $viewModel.title, tint: viewModel.bowl.tint)
            .padding(18)
            .plate(radius: 26)
    }

    private var bowlBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Which bowl")
                .eyebrow(.goldSoft)
            HStack(spacing: 8) {
                ForEach(BowlSize.allCases) { size in
                    bowlCard(size)
                }
            }
            Text("\(viewModel.bowl.sizeLine). Norm from \(viewModel.bowl.normRange.lowerBound) to \(viewModel.bowl.normRange.upperBound).")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
        .padding(18)
        .plate(radius: 26)
    }

    private func bowlCard(_ size: BowlSize) -> some View {
        let isOn = viewModel.bowl == size
        return Button {
            SoundBoard.shared.play(.toggle)
            Haptics.select()
            withAnimation(.spring(response: 0.38, dampingFraction: 0.75)) {
                viewModel.setBowl(size)
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Image(size.back).resizable().scaledToFit()
                    Image(size.front).resizable().scaledToFit()
                }
                .frame(height: 46)
                .scaleEffect(isOn ? 1.06 : 0.92)
                Text(size.shortTitle)
                    .font(.face(isOn ? .textBold : .textMedium, 14, relativeTo: .subheadline))
                    .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                    .wrapping()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [size.tint, size.tint.opacity(0.7)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.5)))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.cream.opacity(isOn ? 0.35 : 0.08), lineWidth: 0.8)
                    }
                    .shadow(color: isOn ? size.tint.opacity(0.4) : .clear, radius: 10, y: 4)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var numbersBlock: some View {
        VStack(spacing: 8) {
            CountDial(label: "Norm", value: viewModel.norm, range: viewModel.bowl.normRange, unit: "pieces", tint: .satsuma, onChange: viewModel.setNorm)
            CountDial(label: "Clock", value: viewModel.seconds, range: HouseBowlEditorViewModel.secondsRange, unit: "seconds", step: 5, tint: .goldSoft, onChange: viewModel.setSeconds)
            CountDial(label: "Spill limit", value: viewModel.spillLimit, range: HouseBowlEditorViewModel.limitRange, unit: viewModel.spillLimit == 0 ? "no spills" : "may spill", tint: .frost, onChange: viewModel.setLimit)
        }
        .padding(10)
        .plate(radius: 28)
    }

    private var sleeveBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("The sleeve")
                    .eyebrow(.satsuma)
                Spacer(minLength: 0)
                Text(viewModel.sleeveCountLine)
                    .font(.label(12))
                    .foregroundStyle(viewModel.sleeve.count < viewModel.minimumSleeve ? Color.flame : Color.creamDim)
                    .multilineTextAlignment(.trailing)
                    .wrapping()
            }
            SegmentPlate(options: PieceTap.allCases, selection: $pieceTap, title: \.title, tint: .goldSoft)
            piecesBlock
            HStack(spacing: 8) {
                Button {
                    viewModel.add(.satsuma)
                } label: {
                    addLabel(.satsuma)
                }
                .buttonStyle(RindButtonStyle(tint: .satsuma, compact: true))
                Button {
                    viewModel.add(.orange)
                } label: {
                    addLabel(.orange)
                }
                .buttonStyle(RindButtonStyle(tint: .flame, compact: true))
                Spacer(minLength: 0)
            }
            .disabled(!viewModel.canAdd)
            HStack(spacing: 8) {
                Button("From the crate", action: viewModel.fillFromCrate)
                    .buttonStyle(RindButtonStyle(tint: .goldSoft, compact: true))
                Button("Empty", action: viewModel.askClearSleeve)
                    .buttonStyle(RindButtonStyle(tint: .creamDim, compact: true))
                    .disabled(viewModel.sleeve.isEmpty)
                Spacer(minLength: 0)
            }
            Text(viewModel.crateLine)
                .font(.copy(12))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
        .padding(18)
        .plate(radius: 26)
    }

    @ViewBuilder
    private var piecesBlock: some View {
        if viewModel.sleeve.isEmpty {
            Text("The sleeve is empty. Add pieces in the order they will drop.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.cream.opacity(0.15), style: StrokeStyle(lineWidth: 1, dash: [4, 5])))
        } else {
            ChipFlow(spacing: 6) {
                ForEach(Array(viewModel.sleeve.enumerated()), id: \.offset) { index, kind in
                    Button {
                        pieceTap == .flip ? viewModel.flip(at: index) : viewModel.remove(at: index)
                    } label: {
                        ZStack(alignment: .bottomTrailing) {
                            Image(kind.plainImage)
                                .resizable()
                                .frame(width: kind == .orange ? 36 : 30, height: kind == .orange ? 36 : 30)
                                .frame(width: 40, height: 40)
                            Text("\(index + 1)")
                                .font(.face(.textBold, 9, relativeTo: .caption2))
                                .foregroundStyle(Color.cream)
                                .padding(3)
                                .background(Circle().fill(index < viewModel.norm ? Color.wine : Color.cellar.opacity(0.85)))
                        }
                    }
                    .buttonStyle(PressableStyle(scale: 0.85))
                }
            }
        }
    }

    private func addLabel(_ kind: FruitKind) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "plus")
                .font(.system(size: 11, weight: .bold))
            Image(kind.plainImage).resizable().frame(width: 18, height: 18)
            Text(kind.title)
        }
    }

    @ViewBuilder
    private var issuesBlock: some View {
        if !viewModel.issues.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(viewModel.issues, id: \.self) { issue in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(Color.flame)
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)
                        Text(issue)
                            .font(.label(13))
                            .foregroundStyle(Color.goldSoft)
                            .wrapping()
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.cherry.opacity(0.14))
                    .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.flame.opacity(0.35), lineWidth: 0.8) }
            }
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }

    private var saveBlock: some View {
        VStack(spacing: 10) {
            Text(viewModel.preview.conditionLine)
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
            Button(viewModel.isNew ? "Set it on the sideboard" : "Keep the changes") {
                hideKeyboard()
                if viewModel.save() { dismiss() }
            }
            .buttonStyle(PeelButtonStyle())
            .disabled(!viewModel.canSave)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: viewModel.issues)
    }
}
