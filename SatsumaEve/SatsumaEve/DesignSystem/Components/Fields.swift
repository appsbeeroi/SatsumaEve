import SwiftUI

struct PeelField: View {
    let label: String
    let prompt: String
    @Binding var text: String
    var multiline = false
    var tint: Color = .satsuma
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .eyebrow(focused ? tint : .creamDim)
                .wrapping()
            field
                .font(.face(.textMedium, 17, relativeTo: .body))
                .foregroundStyle(Color.cream)
                .tint(tint)
                .focused($focused)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.cellar.opacity(0.55))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(focused ? tint.opacity(0.8) : Color.cream.opacity(0.1), lineWidth: focused ? 1.4 : 0.8)
                        }
                }
                .animation(.easeOut(duration: 0.2), value: focused)
        }
    }

    @ViewBuilder
    private var field: some View {
        if multiline {
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color.muted), axis: .vertical)
        } else {
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color.muted))
                .submitLabel(.done)
        }
    }
}

struct CountDial: View {
    let label: String
    let value: Int
    let range: ClosedRange<Int>
    var unit: String = ""
    var step: Int = 1
    var tint: Color = .satsuma
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .eyebrow()
                    .wrapping()
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(value)")
                        .font(.number(30))
                        .foregroundStyle(Color.cream)
                        .contentTransition(.numericText(value: Double(value)))
                    if !unit.isEmpty {
                        Text(unit)
                            .font(.label(13))
                            .foregroundStyle(Color.creamDim)
                    }
                }
            }
            Spacer(minLength: 0)
            dialButton("minus", enabled: value - step >= range.lowerBound) { onChange(value - step) }
            dialButton("plus", enabled: value + step <= range.upperBound) { onChange(value + step) }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.cellar.opacity(0.5))
        }
    }

    private func dialButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            SoundBoard.shared.play(.tick)
            Haptics.select()
            withAnimation(.snappy) { action() }
        } label: {
            Image(systemName: symbol)
        }
        .buttonStyle(OrbButtonStyle(tint: tint, size: 42, filled: enabled))
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }
}
