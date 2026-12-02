import SwiftUI

struct PourBriefView: View {
    @State var viewModel: PourBriefViewModel
    var onEdit: (String) -> Void = { _ in }
    var onFold: (BowlLayout) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.layout?.title ?? "Pour brief", tint: viewModel.layout?.bowl.tint ?? .satsuma, onClose: { dismiss() })
            if let layout = viewModel.layout {
                ScrollView {
                    VStack(spacing: 16) {
                        heroBlock(layout)
                        conditionBlock(layout)
                        recordBlock
                        sleeveBlock(layout)
                        rulesBlock
                        if layout.isHouse {
                            linkedBlock
                        }
                        actionsBlock(layout)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
            } else {
                EmptyState(illustration: .emptySideboard, title: "This bowl is gone", message: "It was broken from the sideboard while the brief was open.")
                    .frame(maxHeight: .infinity)
            }
        }
        .wineSheet()
    }

    private func heroBlock(_ layout: BowlLayout) -> some View {
        ZStack {
            Ellipse()
                .fill(layout.bowl.tint.opacity(0.3))
                .frame(width: 240, height: 120)
                .blur(radius: 40)
            ZStack {
                Image(layout.bowl.back).resizable().scaledToFit()
                Image(layout.bowl.front).resizable().scaledToFit()
            }
            .frame(width: min(layout.bowl.artSize.width, 260))
            .shadow(color: .black.opacity(0.35), radius: 16, y: 10)
            if viewModel.isOnTable {
                TagBadge(title: "On the table", tint: .satsuma)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
    }

    private func conditionBlock(_ layout: BowlLayout) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(layout.conditionLine)
                .font(.face(.textSemi, 16, relativeTo: .headline))
                .foregroundStyle(Color.cream)
                .wrapping()
            HStack(spacing: 8) {
                StatBadge(title: "Norm", value: "\(layout.norm)", tint: .satsuma)
                StatBadge(title: "Clock", value: "\(layout.seconds)s", tint: .goldSoft)
                StatBadge(title: "Spill limit", value: "\(layout.spillLimit)", tint: .frost)
            }
            Text("\(layout.bowl.title) · \(layout.bowl.sizeLine)")
                .font(.copy(13))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private var recordBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Best so far")
                    .eyebrow(.goldSoft)
                Spacer(minLength: 0)
                StarRow(earned: viewModel.record.bestStars, size: 22)
            }
            HStack(spacing: 8) {
                StatBadge(title: "Attempts", value: "\(viewModel.record.attempts)")
                StatBadge(title: "Seals", value: "\(viewModel.record.seals)", tint: .leaf)
            }
            HStack(spacing: 8) {
                StatBadge(title: "Best clock", value: viewModel.bestLine, tint: .goldSoft)
                StatBadge(title: "Fewest spills", value: viewModel.fewestLine, tint: .frost)
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private func sleeveBlock(_ layout: BowlLayout) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("The sleeve, in order")
                .eyebrow(.satsuma)
            Text(layout.sleeveLine)
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .wrapping()
            ChipFlow(spacing: 6) {
                ForEach(Array(layout.sleeve.enumerated()), id: \.offset) { index, kind in
                    ZStack(alignment: .bottomTrailing) {
                        Image(kind.plainImage)
                            .resizable()
                            .frame(width: kind == .orange ? 34 : 28, height: kind == .orange ? 34 : 28)
                        Text("\(index + 1)")
                            .font(.face(.textBold, 9, relativeTo: .caption2))
                            .foregroundStyle(Color.cream)
                            .padding(3)
                            .background(Circle().fill(Color.cellar.opacity(0.85)))
                            .offset(x: 4, y: 4)
                    }
                    .frame(width: 38, height: 38)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private var rulesBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How the stars come")
                .eyebrow(.goldSoft)
            ForEach(viewModel.starRules, id: \.stars) { rule in
                HStack(spacing: 12) {
                    StarRow(earned: rule.stars, size: 14, spacing: 1)
                    Text(rule.line)
                        .font(.copy(14))
                        .foregroundStyle(Color.cream)
                        .wrapping()
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private var linkedBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Linked crate lots")
                .eyebrow(.satsuma)
            if viewModel.linkedLots.isEmpty {
                Text("No crate lot points here yet. Link one from the Crate tab to fill this sleeve faster.")
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            } else {
                ForEach(viewModel.linkedLots) { lot in
                    HStack(spacing: 10) {
                        Image(lot.kind.plainImage).resizable().frame(width: 24, height: 24)
                        Text(lot.name)
                            .font(.label(15))
                            .foregroundStyle(Color.cream)
                            .wrapping()
                        Spacer(minLength: 0)
                        Text(lot.countLine)
                            .font(.copy(13))
                            .foregroundStyle(Color.creamDim)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private func actionsBlock(_ layout: BowlLayout) -> some View {
        VStack(spacing: 10) {
            if let line = viewModel.otherLine {
                Text(line)
                    .font(.copy(13))
                    .foregroundStyle(Color.goldSoft)
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
            Button(viewModel.pourTitle) {
                dismiss()
                viewModel.pour()
            }
            .buttonStyle(PeelButtonStyle())
            if layout.isHouse {
                HStack(spacing: 10) {
                    Button("Edit the bowl") { onEdit(layout.id) }
                        .buttonStyle(RindButtonStyle())
                    Button("Fold away") {
                        onFold(layout)
                        dismiss()
                    }
                    .buttonStyle(RindButtonStyle(tint: .creamDim))
                }
            }
        }
        .padding(.top, 4)
    }
}
