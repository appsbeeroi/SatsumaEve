import SwiftUI

struct TallyView: View {
    @State private var viewModel = TallyViewModel()

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            ScrollView {
                VStack(spacing: 22) {
                    if viewModel.hasNights {
                        summaryBlock
                        pinnedBlock
                        nightsBlock
                    } else {
                        EmptyState(illustration: .emptyTally, title: "The tally is still blank", message: "Seal a bowl on the Pour tab. Every seal is kept here with the shape of the pile, the clock and a line for the guests.")
                            .plate(radius: 28)
                            .padding(.horizontal, 20)
                    }
                    papersBlock
                }
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.detail) { target in
            KeptPourView(viewModel: KeptPourViewModel(nightID: target.id))
        }
        .sheet(item: $viewModel.paperEditor) { editor in
            PaperEditorView(viewModel: editor)
        }
    }

    private var headerBlock: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Tally") {
            Image(.waxSeal)
                .resizable()
                .frame(width: 48, height: 48)
                .shadow(color: Color.flame.opacity(0.4), radius: 10)
        }
    }

    private var summaryBlock: some View {
        HStack(spacing: 8) {
            StatBadge(title: "Kept", value: "\(viewModel.totalCount)", tint: .satsuma)
            StatBadge(title: "Three stars", value: "\(viewModel.threeStarCount)", tint: .gold)
            StatBadge(title: "Best clock", value: viewModel.bestClockLine, tint: .goldSoft)
        }
        .padding(.horizontal, 20)
        .animation(.snappy, value: viewModel.filter)
    }

    private var pinnedBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Pinned nights", line: "\(viewModel.pinned.count) of \(PinDesk.ceiling) spots taken", tint: .satsuma)
                .padding(.horizontal, 20)
            if viewModel.pinned.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "pin")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.satsuma)
                    Text("Pin a night with the pin button. Up to three stay up here.")
                        .font(.copy(14))
                        .foregroundStyle(Color.creamDim)
                        .wrapping()
                    Spacer(minLength: 0)
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.cream.opacity(0.14), style: StrokeStyle(lineWidth: 1, dash: [4, 5])))
                .padding(.horizontal, 20)
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(viewModel.pinned) { night in
                            pinnedCard(night)
                                .transition(.scale(scale: 0.9).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 6)
                }
                .scrollClipDisabled()
                .scrollIndicators(.hidden)
            }
        }
    }

    private func pinnedCard(_ night: KeptNight) -> some View {
        Button {
            viewModel.open(night)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                MiniBowl(bowl: night.bowl, pieces: night.pieces)
                    .frame(width: 168)
                Text(night.layoutTitle)
                    .font(.face(.textBold, 15, relativeTo: .headline))
                    .foregroundStyle(Color.cream)
                    .multilineTextAlignment(.leading)
                    .wrapping()
                HStack {
                    StarRow(earned: night.stars, size: 14, spacing: 1)
                    Spacer(minLength: 0)
                    Text(night.date.formatted(.dateTime.day().month(.abbreviated)))
                        .font(.label(11))
                        .foregroundStyle(Color.creamDim)
                }
            }
            .padding(12)
            .frame(width: 192, alignment: .leading)
            .plate(radius: 24, tint: .panelRaised, glow: .satsuma)
            .overlay(alignment: .topTrailing) {
                Image(systemName: "pin.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.cellar)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color.satsuma))
                    .offset(x: 6, y: -6)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.97))
    }

    private var nightsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Kept nights", line: viewModel.filterLine)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(TallyViewModel.Filter.allCases, id: \.self) { filter in
                        filterChip(filter)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            let nights = viewModel.nights
            if nights.isEmpty {
                Text(viewModel.emptyFilterLine)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .multilineTextAlignment(.center)
                    .wrapping()
                    .frame(maxWidth: .infinity)
                    .padding(22)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.cream.opacity(0.14), style: StrokeStyle(lineWidth: 1, dash: [4, 5])))
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(nights) { night in
                        nightCell(night)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .animation(.spring(response: 0.42, dampingFraction: 0.84), value: viewModel.filter)
    }

    private func filterChip(_ filter: TallyViewModel.Filter) -> some View {
        let isOn = viewModel.filter == filter
        return Button {
            SoundBoard.shared.play(.toggle)
            Haptics.select()
            viewModel.filter = filter
        } label: {
            Text(filter.title)
                .font(.face(isOn ? .textBold : .textMedium, 14, relativeTo: .subheadline))
                .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background {
                    Capsule(style: .continuous)
                        .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [Color.goldSoft, Color.gold], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.55)))
                        .overlay { Capsule(style: .continuous).strokeBorder(Color.cream.opacity(isOn ? 0.3 : 0.1), lineWidth: 0.8) }
                }
        }
        .buttonStyle(PressableStyle(scale: 0.94))
    }

    private func nightCell(_ night: KeptNight) -> some View {
        Button {
            viewModel.open(night)
        } label: {
            HStack(spacing: 14) {
                MiniBowl(bowl: night.bowl, pieces: night.pieces)
                    .frame(width: 96)
                VStack(alignment: .leading, spacing: 4) {
                    Text(night.layoutTitle)
                        .font(.face(.textBold, 16, relativeTo: .headline))
                        .foregroundStyle(Color.cream)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                    Text("\(night.sceneTitle) · \(night.dateLine)")
                        .font(.label(11))
                        .foregroundStyle(Color.goldSoft)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                    Text(night.statsLine)
                        .font(.copy(12))
                        .foregroundStyle(Color.creamDim)
                        .multilineTextAlignment(.leading)
                        .wrapping()
                    if !night.guestLine.isEmpty {
                        Text("\u{201C}\(night.guestLine)\u{201D}")
                            .font(.face(.textMedium, 13, relativeTo: .footnote))
                            .italic()
                            .foregroundStyle(Color.cream.opacity(0.85))
                            .multilineTextAlignment(.leading)
                            .wrapping()
                    }
                    StarRow(earned: night.stars, size: 14, spacing: 1)
                        .padding(.top, 2)
                }
                Spacer(minLength: 0)
                Button {
                    viewModel.togglePin(night)
                } label: {
                    Image(systemName: night.isPinned ? "pin.fill" : "pin")
                }
                .buttonStyle(OrbButtonStyle(tint: .satsuma, size: 36, filled: night.isPinned))
            }
            .padding(12)
            .plate(radius: 24)
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }

    private var papersBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Paper tallies", line: "Notes in your own hand, kept next to the seals", tint: .cream) {
                Button(action: viewModel.newPaper) {
                    Image(systemName: "square.and.pencil")
                }
                .buttonStyle(OrbButtonStyle(tint: .goldSoft, size: 40, filled: true))
            }
            if viewModel.papers.isEmpty {
                Button(action: viewModel.newPaper) {
                    paperCard(title: "Write the first note", text: "Who sat where, who won the last orange, what to try next year.", date: nil, tilt: -1.2)
                        .opacity(0.7)
                }
                .buttonStyle(PressableStyle(scale: 0.98))
            } else {
                ForEach(Array(viewModel.papers.enumerated()), id: \.element.id) { index, paper in
                    Button {
                        viewModel.edit(paper)
                    } label: {
                        paperCard(title: paper.title, text: paper.text, date: paper.date, tilt: index % 2 == 0 ? -1.2 : 1)
                    }
                    .buttonStyle(PressableStyle(scale: 0.98))
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func paperCard(title: String, text: String, date: Date?, tilt: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.face(.displayBold, 18, relativeTo: .headline))
                    .foregroundStyle(Color.wine)
                    .multilineTextAlignment(.leading)
                    .wrapping()
                Spacer(minLength: 8)
                if let date {
                    Text(date.formatted(.dateTime.day().month(.abbreviated)))
                        .font(.label(11))
                        .foregroundStyle(Color.cherry.opacity(0.8))
                }
            }
            Text(text)
                .font(.face(.textMedium, 14, relativeTo: .body))
                .foregroundStyle(Color.cellar.opacity(0.85))
                .multilineTextAlignment(.leading)
                .wrapping()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(LinearGradient(colors: [Color.cream, Color.goldSoft.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(Color.cherry.opacity(0.5))
                        .frame(width: 60, height: 14)
                        .offset(y: -6)
                }
                .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
        }
        .rotationEffect(.degrees(tilt))
        .padding(.vertical, 4)
    }
}
