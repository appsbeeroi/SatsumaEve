import SwiftUI

struct PieceCardView: View {
    @State var viewModel: PieceCardViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Piece card", title: viewModel.kind.title, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 18) {
                    fruitBlock
                    noteBlock
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .wineSheet()
    }

    private var fruitBlock: some View {
        HStack(spacing: 16) {
            Image(viewModel.kind.image)
                .resizable()
                .frame(width: 84, height: 84)
                .shadow(color: viewModel.kind.tint.opacity(0.5), radius: 14)
            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.statusTitle)
                    .font(.face(.displayBold, 20, relativeTo: .title3))
                    .foregroundStyle(viewModel.isInBowl ? Color.leaf : Color.goldSoft)
                    .wrapping()
                Text(viewModel.statusLine)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .wrapping()
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26)
    }

    private var noteBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            PeelField(label: "For whom", prompt: "Add a note for this piece", text: $viewModel.note, multiline: true)
            Button("Keep the line") {
                hideKeyboard()
                viewModel.save()
                dismiss()
            }
            .buttonStyle(PeelButtonStyle())
            .disabled(!viewModel.canSave)
            if viewModel.hasNote {
                Button("Erase the line") {
                    viewModel.erase()
                    dismiss()
                }
                .buttonStyle(RindButtonStyle(tint: .flame))
            }
        }
        .padding(18)
        .plate(radius: 26)
    }
}
