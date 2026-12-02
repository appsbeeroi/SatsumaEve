import SwiftUI

struct LotLinkView: View {
    @State var viewModel: LotLinkViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Lot link", title: viewModel.lot?.name ?? "Lot", tint: .leaf, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    introBlock
                    if viewModel.bowls.isEmpty {
                        EmptyState(illustration: .emptyHouse, title: "No house bowl to point at", message: "Set a house bowl on the Sideboard first. A lot can point to one of them and fill its sleeve.")
                            .plate(radius: 28)
                    } else {
                        bowlsBlock
                        insertBlock
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
        }
        .bowlAlert($viewModel.alert)
        .wineSheet()
    }

    private var introBlock: some View {
        HStack(spacing: 14) {
            if let lot = viewModel.lot {
                Image(lot.kind.image)
                    .resizable()
                    .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(lot.countLine)
                        .font(.label(16))
                        .foregroundStyle(Color.cream)
                        .wrapping()
                    Text("A lot points to one house bowl. Pick it, then add the pieces to the end of its sleeve.")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wrapping()
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .plate(radius: 24)
    }

    private var bowlsBlock: some View {
        VStack(spacing: 10) {
            ForEach(viewModel.bowls) { bowl in
                let linked = viewModel.isLinked(bowl)
                Button {
                    viewModel.toggleLink(bowl)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Image(bowl.bowl.back).resizable().scaledToFit()
                            Image(bowl.bowl.front).resizable().scaledToFit()
                        }
                        .frame(width: 54)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(bowl.title)
                                .font(.label(16))
                                .foregroundStyle(Color.cream)
                                .multilineTextAlignment(.leading)
                                .wrapping()
                            Text(viewModel.line(for: bowl))
                                .font(.copy(12))
                                .foregroundStyle(Color.creamDim)
                                .multilineTextAlignment(.leading)
                                .wrapping()
                        }
                        Spacer(minLength: 0)
                        ZStack {
                            Circle()
                                .strokeBorder(linked ? Color.leaf : Color.cream.opacity(0.25), lineWidth: 2)
                            if linked {
                                Circle().fill(Color.leaf).padding(5)
                            }
                        }
                        .frame(width: 26, height: 26)
                    }
                    .padding(14)
                    .plate(radius: 22, tint: linked ? .panelRaised : .panel, glow: linked ? .leaf : nil)
                }
                .buttonStyle(PressableStyle(scale: 0.98))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.linkedBowl?.id)
    }

    @ViewBuilder
    private var insertBlock: some View {
        VStack(spacing: 10) {
            if let line = viewModel.lastLine {
                Text(line)
                    .font(.label(13))
                    .foregroundStyle(Color.leaf)
                    .multilineTextAlignment(.center)
                    .wrapping()
                    .transition(.opacity)
            }
            Button(viewModel.linkedBowl.map { "Add to \($0.title)" } ?? "Pick a bowl first", action: viewModel.askInsert)
                .buttonStyle(PeelButtonStyle(tint: .leaf, deep: Color.leaf.opacity(0.7)))
                .disabled(viewModel.linkedBowl == nil)
        }
        .padding(.top, 4)
    }
}
