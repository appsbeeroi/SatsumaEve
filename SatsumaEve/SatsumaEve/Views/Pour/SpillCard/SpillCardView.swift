import SwiftUI

struct SpillCardView: View {
    @State var viewModel: SpillCardViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "In the gutter", title: "Spill card", tint: .flame, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 18) {
                    gutterBlock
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

    private var gutterBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack {
                Image(.gutter)
                    .resizable()
                    .frame(height: 52)
                Image(viewModel.kind.plainImage)
                    .resizable()
                    .frame(width: 44, height: 44)
                    .offset(y: -4)
            }
            Text(viewModel.sideLine)
                .font(.face(.displayBold, 20, relativeTo: .title3))
                .foregroundStyle(Color.cream)
                .wrapping()
            Text(viewModel.orderLine)
                .font(.copy(14))
                .foregroundStyle(viewModel.isOverLimit ? Color.flame : Color.creamDim)
                .wrapping()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .plate(radius: 26, glow: .flame)
    }

    private var noteBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            PeelField(label: "For whom", prompt: "Add a note for this piece", text: $viewModel.note, multiline: true, tint: .flame)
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
