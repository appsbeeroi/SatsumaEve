import SwiftUI

struct KeptPourView: View {
    @State var viewModel: KeptPourViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.night?.sceneTitle ?? "Kept pour", title: viewModel.night?.layoutTitle ?? "Kept pour", onClose: { dismiss() }) {
                if let night = viewModel.night {
                    Button(action: viewModel.togglePin) {
                        Image(systemName: night.isPinned ? "pin.fill" : "pin")
                    }
                    .buttonStyle(OrbButtonStyle(tint: .satsuma, size: 40, filled: night.isPinned))
                }
            }
            if let night = viewModel.night {
                ScrollView {
                    VStack(spacing: 16) {
                        bowlBlock(night)
                        statsBlock(night)
                        linesBlock(night)
                        compareBlock(night)
                        actionsBlock
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
            } else {
                EmptyState(illustration: .emptyTally, title: "This night was struck", message: "It is no longer on the tally.")
                    .frame(maxHeight: .infinity)
            }
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.editor) { editor in
            TallyEditorView(viewModel: editor)
        }
        .wineSheet()
    }

    private func bowlBlock(_ night: KeptNight) -> some View {
        VStack(spacing: 12) {
            MiniBowl(bowl: night.bowl, pieces: night.pieces)
            HStack {
                StarRow(earned: night.stars, size: 26)
                Spacer(minLength: 0)
                Text(night.dateLine)
                    .font(.label(12))
                    .foregroundStyle(Color.creamDim)
                    .multilineTextAlignment(.trailing)
                    .wrapping()
            }
        }
        .padding(14)
        .plate(radius: 28, glow: night.bowl.tint)
    }

    private func statsBlock(_ night: KeptNight) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                StatBadge(title: "In bowl", value: "\(night.landed)/\(night.norm)", tint: .satsuma)
                StatBadge(title: "Spilled", value: "\(night.spilled)/\(night.spillLimit)", tint: .frost)
                StatBadge(title: "Left", value: "\(night.secondsLeft)s", tint: .goldSoft)
            }
            Text("\(night.isHouse ? "House bowl" : night.bowl.title) · poured from the \(night.source.title.lowercased()) · \(night.seconds) second clock")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .frame(maxWidth: .infinity, alignment: .leading)
                .wrapping()
        }
    }

    private func linesBlock(_ night: KeptNight) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("For the guests")
                .eyebrow(.goldSoft)
            Text(night.guestLine.isEmpty ? "No line yet. Add one in the tally editor." : "\u{201C}\(night.guestLine)\u{201D}")
                .font(.face(.textMedium, 16, relativeTo: .body))
                .italic(!night.guestLine.isEmpty)
                .foregroundStyle(night.guestLine.isEmpty ? Color.muted : Color.cream)
                .wrapping()
            if !night.note.isEmpty {
                Hairline()
                Text("Host's note")
                    .eyebrow(.goldSoft)
                Text(night.note)
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private func compareBlock(_ night: KeptNight) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Compare with the same bowl")
                .eyebrow(.satsuma)
            if viewModel.candidates.isEmpty {
                Text("This is the only kept night on \(night.layoutTitle). Seal it again to set two nights side by side.")
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.candidates) { other in
                            candidateChip(other, isOn: night.compareID == other.id)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                if let other = viewModel.compared {
                    sideBySide(night, other)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private func candidateChip(_ other: KeptNight, isOn: Bool) -> some View {
        Button {
            viewModel.compare(with: other)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.shortDate(other))
                    .font(.label(12))
                    .foregroundStyle(isOn ? Color.cellar : Color.cream)
                StarRow(earned: other.stars, size: 12, spacing: 1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [Color.satsuma, Color.flame], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.55)))
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private func sideBySide(_ night: KeptNight, _ other: KeptNight) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                VStack(spacing: 6) {
                    MiniBowl(bowl: night.bowl, pieces: night.pieces)
                    Text("This night")
                        .eyebrow(.satsuma)
                }
                VStack(spacing: 6) {
                    MiniBowl(bowl: other.bowl, pieces: other.pieces)
                    Text(viewModel.shortDate(other))
                        .eyebrow()
                        .multilineTextAlignment(.center)
                        .wrapping()
                }
            }
            VStack(spacing: 8) {
                ForEach(viewModel.deltas) { delta in
                    HStack {
                        Text(delta.mine)
                            .font(.number(16))
                            .foregroundStyle(delta.better == true ? Color.leaf : Color.cream)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(delta.title)
                            .font(.label(12))
                            .foregroundStyle(Color.creamDim)
                            .multilineTextAlignment(.center)
                            .wrapping()
                        Text(delta.theirs)
                            .font(.number(16))
                            .foregroundStyle(delta.better == false ? Color.leaf : Color.cream)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.cellar.opacity(0.45)))
                }
            }
            if let verdict = viewModel.verdict {
                Text(verdict)
                    .font(.label(14))
                    .foregroundStyle(Color.goldSoft)
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
            PeelField(label: "What changed", prompt: "Note what changed between the two nights", text: $viewModel.compareNote, multiline: true)
            if viewModel.noteChanged {
                Button("Keep the comparison") {
                    hideKeyboard()
                    viewModel.saveCompareNote()
                }
                .buttonStyle(RindButtonStyle(tint: .satsuma))
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: viewModel.noteChanged)
    }

    private var actionsBlock: some View {
        VStack(spacing: 10) {
            if viewModel.canPourAgain {
                Button("Pour this bowl again") {
                    dismiss()
                    viewModel.pourAgain()
                }
                .buttonStyle(PeelButtonStyle())
            }
            Button("Edit the tally", action: viewModel.openEditor)
                .buttonStyle(RindButtonStyle())
        }
        .padding(.top, 4)
    }
}
