import SwiftUI

struct HostCardView: View {
    @State var viewModel: HostCardViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "Host card", title: viewModel.previewTable, tint: .gold, onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 16) {
                    previewBlock
                    fieldsBlock
                    actionsBlock
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .wineSheet()
    }

    private var previewBlock: some View {
        VStack(spacing: 10) {
            Image(.bell)
                .resizable()
                .scaledToFit()
                .frame(height: 54)
                .shadow(color: Color.gold.opacity(0.5), radius: 12)
            Text(viewModel.previewTable)
                .font(.display(26))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text("Hosted by \(viewModel.previewHost)")
                .eyebrow(.goldSoft)
                .multilineTextAlignment(.center)
                .wrapping()
            HStack(spacing: 6) {
                Image(.sparkle).resizable().frame(width: 14, height: 14)
                Text(viewModel.previewLine)
                    .font(.face(.textMedium, 14, relativeTo: .footnote))
                    .italic()
                    .foregroundStyle(Color.goldSoft.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .wrapping()
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(LinearGradient(colors: [Color.panelRaised, Color.wine], startPoint: .top, endPoint: .bottom))
                FrostThread(radius: 24)
                    .padding(8)
            }
            .shadow(color: Color.gold.opacity(0.25), radius: 20, y: 10)
        }
    }

    private var fieldsBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            PeelField(label: "Table name", prompt: "Name your table", text: $viewModel.tableName, tint: .gold)
            PeelField(label: "Host name", prompt: "Your name", text: $viewModel.hostName, tint: .gold)
            VStack(alignment: .leading, spacing: 8) {
                PeelField(label: "Midnight line", prompt: "Shown above the bowl on the Pour tab", text: $viewModel.midnightLine, multiline: true, tint: .gold)
                Button(action: viewModel.suggestLine) {
                    HStack(spacing: 6) {
                        Image(.sparkle).resizable().frame(width: 14, height: 14)
                        Text("Suggest a line")
                    }
                }
                .buttonStyle(RindButtonStyle(tint: .goldSoft, compact: true))
            }
            if let issue = viewModel.issue {
                Text(issue)
                    .font(.label(13))
                    .foregroundStyle(Color.goldSoft)
                    .wrapping()
            }
        }
        .padding(18)
        .plate(radius: 26)
    }

    private var actionsBlock: some View {
        Button("Keep the card") {
            hideKeyboard()
            if viewModel.save() { dismiss() }
        }
        .buttonStyle(PeelButtonStyle(tint: .goldSoft, deep: .gold))
        .disabled(!viewModel.canSave)
    }
}
