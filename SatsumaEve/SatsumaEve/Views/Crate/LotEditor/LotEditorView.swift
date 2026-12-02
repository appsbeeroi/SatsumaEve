import SwiftUI

struct LotEditorView: View {
    @State var viewModel: LotEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.heading, tint: viewModel.kind.tint, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    heroBlock
                    if viewModel.isBuiltIn {
                        builtInBlock
                    } else {
                        nameBlock
                        kindBlock
                    }
                    countBlock
                    originBlock
                    marksBlock
                    actionsBlock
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

    private var heroBlock: some View {
        ZStack {
            Image(.crate)
                .resizable()
                .scaledToFit()
                .frame(width: 170)
                .offset(y: 26)
                .opacity(viewModel.isPacked ? 1 : 0.35)
            HStack(spacing: -10) {
                ForEach(0..<min(viewModel.count, 5), id: \.self) { index in
                    Image(viewModel.kind.image)
                        .resizable()
                        .frame(width: viewModel.kind == .orange ? 54 : 46, height: viewModel.kind == .orange ? 54 : 46)
                        .offset(y: index % 2 == 0 ? 0 : -10)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .offset(y: viewModel.isPacked ? -10 : -30)
            if viewModel.count > 5 {
                Text("+\(viewModel.count - 5)")
                    .font(.number(16))
                    .foregroundStyle(Color.cellar)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.goldSoft))
                    .offset(x: 110, y: -36)
            }
        }
        .frame(height: 170)
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.4, dampingFraction: 0.72), value: viewModel.count)
        .animation(.spring(response: 0.4, dampingFraction: 0.72), value: viewModel.isPacked)
    }

    private var builtInBlock: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.gold)
            Text("\(viewModel.heading) is a house lot. Its name and fruit stay, and it never leaves the crate. Count, origin and marks are yours to change.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .wrapping()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 22)
    }

    private var nameBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            PeelField(label: "Lot name", prompt: "Name this lot", text: $viewModel.name, tint: viewModel.kind.tint)
            if let issue = viewModel.nameIssue {
                Text(issue)
                    .font(.label(12))
                    .foregroundStyle(Color.goldSoft)
                    .wrapping()
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private var kindBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fruit")
                .eyebrow(.goldSoft)
            HStack(spacing: 10) {
                ForEach(FruitKind.allCases) { kind in
                    kindCard(kind)
                }
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private func kindCard(_ kind: FruitKind) -> some View {
        let isOn = viewModel.kind == kind
        return Button {
            SoundBoard.shared.play(.toggle)
            Haptics.select()
            withAnimation(.spring(response: 0.36, dampingFraction: 0.72)) {
                viewModel.setKind(kind)
            }
        } label: {
            HStack(spacing: 10) {
                Image(kind.image)
                    .resizable()
                    .frame(width: 38, height: 38)
                    .rotationEffect(.degrees(isOn ? -12 : 0))
                VStack(alignment: .leading, spacing: 2) {
                    Text(kind.title)
                        .font(.face(isOn ? .textBold : .textMedium, 16, relativeTo: .headline))
                        .foregroundStyle(isOn ? Color.cellar : Color.cream)
                    Text(kind == .satsuma ? "Light, rolls far" : "Heavy, sits low")
                        .font(.copy(12))
                        .foregroundStyle(isOn ? Color.cellar.opacity(0.75) : Color.creamDim)
                        .wrapping()
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [kind.tint, kind.tint.opacity(0.7)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.cellar.opacity(0.5)))
                    .shadow(color: isOn ? kind.tint.opacity(0.4) : .clear, radius: 10, y: 4)
            }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private var countBlock: some View {
        CountDial(label: "Pieces in the lot", value: viewModel.count, range: LotEditorViewModel.countRange, unit: viewModel.count == 1 ? viewModel.kind.title.lowercased() : viewModel.kind.plural, tint: viewModel.kind.tint, onChange: viewModel.setCount)
            .padding(6)
            .plate(radius: 26)
    }

    private var originBlock: some View {
        PeelField(label: "Where it came from", prompt: "Where the fruit came from", text: $viewModel.origin, multiline: true, tint: viewModel.kind.tint)
            .padding(18)
            .plate(radius: 26)
    }

    private var marksBlock: some View {
        VStack(spacing: 0) {
            markRow(title: "Packed", line: viewModel.isPacked ? "Still in the crate" : "Set out on the table", isOn: viewModel.isPacked, tint: .satsuma) {
                SoundBoard.shared.play(.toggle)
                viewModel.isPacked.toggle()
            }
            Hairline().padding(.vertical, 12)
            markRow(title: "Open this first", line: "New house bowls start their sleeve with this lot", isOn: viewModel.opensFirst, tint: .gold) {
                SoundBoard.shared.play(.toggle)
                viewModel.opensFirst.toggle()
            }
            if let bowl = viewModel.linkedTitle {
                Hairline().padding(.vertical, 12)
                HStack(spacing: 8) {
                    Image(systemName: "link")
                        .font(.system(size: 12, weight: .bold))
                    Text("Points to \(bowl)")
                        .font(.label(14))
                        .wrapping()
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Color.leaf)
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private func markRow(title: String, line: String, isOn: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.label(16))
                    .foregroundStyle(Color.cream)
                    .wrapping()
                Text(line)
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
            Spacer(minLength: 0)
            PeelToggle(isOn: isOn, tint: tint, action: action)
        }
    }

    private var actionsBlock: some View {
        VStack(spacing: 10) {
            Button(viewModel.isNew ? "Pack it in the crate" : "Keep the changes") {
                hideKeyboard()
                if viewModel.save() { dismiss() }
            }
            .buttonStyle(PeelButtonStyle())
            .disabled(!viewModel.canSave)
            if !viewModel.isNew, !viewModel.isBuiltIn {
                Button("Take it out of the crate") {
                    viewModel.askDelete { dismiss() }
                }
                .buttonStyle(RindButtonStyle(tint: .flame))
            }
        }
        .padding(.top, 4)
    }
}
