import SwiftUI

struct CrateView: View {
    @State private var viewModel = CrateViewModel()
    @FocusState private var searching: Bool

    var body: some View {
        VStack(spacing: 0) {
            headerBlock
            ScrollView {
                VStack(spacing: 18) {
                    crateBlock
                    searchBlock
                    shelfBlock
                    lotsBlock
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .bowlAlert($viewModel.alert)
        .sheet(item: $viewModel.editor) { editor in
            LotEditorView(viewModel: editor)
        }
        .sheet(item: $viewModel.link) { link in
            LotLinkView(viewModel: link)
                .presentationDetents([.medium, .large])
        }
    }

    private var headerBlock: some View {
        ScreenHeader(eyebrow: viewModel.eyebrow, title: "Crate") {
            Button(action: viewModel.newLot) {
                Image(systemName: "plus")
            }
            .buttonStyle(OrbButtonStyle(tint: .satsuma, size: 46, filled: viewModel.canAdd))
        }
    }

    private var crateBlock: some View {
        HStack(spacing: 16) {
            Image(.crate)
                .resizable()
                .scaledToFit()
                .frame(width: 110)
                .shadow(color: Color.satsuma.opacity(0.35), radius: 16, y: 6)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 14) {
                    counter(title: "Packed", value: viewModel.packedPieces, tint: .satsuma)
                    counter(title: "On the table", value: viewModel.tablePieces, tint: .goldSoft)
                }
                Text(viewModel.openerLine)
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .plate(radius: 28, glow: .satsuma)
    }

    private func counter(title: String, value: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .eyebrow()
                .wrapping()
            Text("\(value)")
                .font(.number(26))
                .foregroundStyle(tint)
                .contentTransition(.numericText(value: Double(value)))
        }
    }

    private var searchBlock: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(searching ? Color.satsuma : Color.muted)
            TextField("", text: $viewModel.query, prompt: Text("Search lots, origins, fruit").foregroundStyle(Color.muted))
                .font(.face(.textMedium, 16, relativeTo: .body))
                .foregroundStyle(Color.cream)
                .tint(.satsuma)
                .focused($searching)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if viewModel.isSearching {
                Button(action: viewModel.clearSearch) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(OrbButtonStyle(tint: .creamDim, size: 28))
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            Capsule(style: .continuous)
                .fill(Color.cellar.opacity(0.6))
                .overlay { Capsule(style: .continuous).strokeBorder(searching ? Color.satsuma.opacity(0.7) : Color.cream.opacity(0.1), lineWidth: searching ? 1.3 : 0.8) }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isSearching)
        .animation(.easeOut(duration: 0.2), value: searching)
    }

    private var shelfBlock: some View {
        SegmentPlate(options: CrateViewModel.Shelf.allCases, selection: $viewModel.shelf, title: \.title, tint: .goldSoft)
    }

    @ViewBuilder
    private var lotsBlock: some View {
        let lots = viewModel.lots
        if lots.isEmpty {
            EmptyState(illustration: .emptyCrate, title: viewModel.emptyTitle, message: viewModel.emptyMessage)
                .plate(radius: 28)
                .transition(.opacity)
        } else {
            LazyVStack(spacing: 12) {
                ForEach(lots) { lot in
                    lotCell(lot)
                        .transition(.asymmetric(insertion: .scale(scale: 0.94).combined(with: .opacity), removal: .opacity))
                }
            }
            .animation(.spring(response: 0.42, dampingFraction: 0.84), value: lots)
        }
    }

    private func lotCell(_ lot: FruitLot) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                viewModel.edit(lot)
            } label: {
                HStack(alignment: .top, spacing: 14) {
                    fruitStack(lot)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 6) {
                            if lot.opensFirst {
                                TagBadge(title: "Opens first", tint: .satsuma)
                            }
                            if lot.isBuiltIn {
                                TagBadge(title: "House", tint: .cellar, ink: .goldSoft)
                            }
                        }
                        Text(lot.name)
                            .font(.face(.displayBold, 19, relativeTo: .headline))
                            .foregroundStyle(Color.cream)
                            .multilineTextAlignment(.leading)
                            .wrapping()
                        Text(lot.origin.isEmpty ? "No origin written down" : lot.origin)
                            .font(.copy(13))
                            .foregroundStyle(lot.origin.isEmpty ? Color.muted : Color.creamDim)
                            .multilineTextAlignment(.leading)
                            .wrapping()
                        if let bowl = viewModel.bowlTitle(for: lot) {
                            HStack(spacing: 5) {
                                Image(systemName: "link")
                                    .font(.system(size: 10, weight: .bold))
                                Text("Points to \(bowl)")
                                    .font(.label(12))
                                    .wrapping()
                            }
                            .foregroundStyle(Color.leaf)
                        }
                    }
                    Spacer(minLength: 0)
                    tagCount(lot)
                }
            }
            .buttonStyle(PressableStyle(scale: 0.98))
            Hairline()
            HStack(spacing: 8) {
                PeelToggle(isOn: lot.isPacked, tint: .satsuma) { viewModel.togglePacked(lot) }
                Text(lot.isPacked ? "Packed" : "On the table")
                    .font(.label(13))
                    .foregroundStyle(lot.isPacked ? Color.cream : Color.goldSoft)
                Spacer(minLength: 0)
                Button {
                    viewModel.toggleFirst(lot)
                } label: {
                    Image(systemName: lot.opensFirst ? "star.fill" : "star")
                }
                .buttonStyle(OrbButtonStyle(tint: .gold, size: 36, filled: lot.opensFirst))
                Button {
                    viewModel.openLink(lot)
                } label: {
                    Image(systemName: "link")
                }
                .buttonStyle(OrbButtonStyle(tint: .leaf, size: 36, filled: lot.linkedBowlID != nil))
                if !lot.isBuiltIn {
                    Button {
                        viewModel.askDelete(lot)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(OrbButtonStyle(tint: .flame, size: 36))
                }
            }
        }
        .padding(16)
        .plate(radius: 26, tint: lot.isPacked ? .panel : .panelRaised, glow: lot.opensFirst ? .satsuma : nil)
    }

    private func fruitStack(_ lot: FruitLot) -> some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [lot.kind.tint.opacity(0.35), .clear], center: .center, startRadius: 2, endRadius: 36))
            Image(lot.kind.plainImage)
                .resizable()
                .frame(width: 30, height: 30)
                .offset(x: -12, y: 10)
                .opacity(lot.count > 1 ? 1 : 0)
            Image(lot.kind.plainImage)
                .resizable()
                .frame(width: 30, height: 30)
                .offset(x: 12, y: 10)
                .opacity(lot.count > 2 ? 1 : 0)
            Image(lot.kind.image)
                .resizable()
                .frame(width: 42, height: 42)
                .offset(y: -6)
        }
        .frame(width: 62, height: 62)
        .saturation(lot.isPacked ? 1 : 0.85)
    }

    private func tagCount(_ lot: FruitLot) -> some View {
        ZStack {
            Image(.tag)
                .resizable()
                .scaledToFit()
                .frame(width: 66)
            Text("\(lot.count)")
                .font(.number(18))
                .foregroundStyle(Color.wine)
                .offset(x: 6)
        }
        .rotationEffect(.degrees(-8))
    }
}
