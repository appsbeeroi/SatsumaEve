import SwiftUI

struct PaperEditorView: View {
    @State var viewModel: PaperEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: viewModel.eyebrow, title: viewModel.heading, tint: .goldSoft, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    paperBlock
                    hintBlock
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

    private var paperBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.dateLine)
                .font(.label(12))
                .foregroundStyle(Color.cherry.opacity(0.8))
            TextField("", text: $viewModel.title, prompt: Text("Heading").foregroundStyle(Color.cellar.opacity(0.35)))
                .font(.face(.displayBold, 24, relativeTo: .title2))
                .foregroundStyle(Color.wine)
                .tint(.cherry)
            Rectangle()
                .fill(Color.cherry.opacity(0.25))
                .frame(height: 1)
            TextField("", text: $viewModel.text, prompt: Text("Write down what happened at the table").foregroundStyle(Color.cellar.opacity(0.35)), axis: .vertical)
                .font(.face(.textMedium, 16, relativeTo: .body))
                .foregroundStyle(Color.cellar)
                .tint(.cherry)
                .frame(minHeight: 160, alignment: .top)
        }
        .padding(22)
        .background {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(LinearGradient(colors: [Color.cream, Color.goldSoft.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(Color.cherry.opacity(0.5))
                        .frame(width: 70, height: 16)
                        .offset(y: -7)
                }
                .shadow(color: .black.opacity(0.4), radius: 14, y: 8)
        }
        .rotationEffect(.degrees(-0.8))
        .padding(.top, 10)
    }

    @ViewBuilder
    private var hintBlock: some View {
        if let hint = viewModel.hint {
            Text(hint)
                .font(.label(13))
                .foregroundStyle(Color.goldSoft)
                .frame(maxWidth: .infinity, alignment: .leading)
                .wrapping()
        }
    }

    private var actionsBlock: some View {
        VStack(spacing: 10) {
            Button(viewModel.isNew ? "Pin it to the tally" : "Keep the note") {
                hideKeyboard()
                if viewModel.save() { dismiss() }
            }
            .buttonStyle(PeelButtonStyle(tint: .goldSoft, deep: .gold))
            .disabled(!viewModel.canSave)
            if !viewModel.isNew {
                Button("Tear it up") {
                    viewModel.askDelete { dismiss() }
                }
                .buttonStyle(RindButtonStyle(tint: .flame))
            }
        }
    }
}
