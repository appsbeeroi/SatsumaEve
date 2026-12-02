import SwiftUI

struct TallyEditorView: View {
    @State var viewModel: TallyEditorViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Tally editor", title: viewModel.title, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    Text(viewModel.dateLine)
                        .font(.label(13))
                        .foregroundStyle(Color.goldSoft)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    fieldsBlock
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

    private var fieldsBlock: some View {
        VStack(spacing: 16) {
            PeelField(label: "A line for the guests", prompt: "Write a line for the guests", text: $viewModel.guestLine, multiline: true)
            PeelField(label: "Host's note", prompt: "A note for the next pour", text: $viewModel.note, multiline: true, tint: .goldSoft)
        }
        .padding(18)
        .plate(radius: 26)
    }

    private var actionsBlock: some View {
        VStack(spacing: 10) {
            Button("Keep the tally") {
                hideKeyboard()
                viewModel.save()
                dismiss()
            }
            .buttonStyle(PeelButtonStyle())
            .disabled(!viewModel.hasChanges)
            Button("Strike this night") {
                viewModel.askDelete { dismiss() }
            }
            .buttonStyle(RindButtonStyle(tint: .flame))
        }
    }
}
