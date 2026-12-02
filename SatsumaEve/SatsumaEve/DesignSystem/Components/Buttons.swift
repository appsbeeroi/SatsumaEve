import SwiftUI

struct PeelButtonStyle: ButtonStyle {
    var tint: Color = .satsuma
    var deep: Color = .flame
    var ink: Color = .cellar
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.face(.textBold, 17, relativeTo: .headline))
            .foregroundStyle(ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background {
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [tint, deep], startPoint: .top, endPoint: .bottom))
                    .overlay(alignment: .top) {
                        Capsule(style: .continuous)
                            .fill(LinearGradient(colors: [Color.white.opacity(0.5), .clear], startPoint: .top, endPoint: .center))
                            .padding(.horizontal, 10)
                            .padding(.top, 2)
                            .frame(height: 22)
                    }
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.8)
                    }
            }
            .shadow(color: deep.opacity(configuration.isPressed ? 0.2 : 0.45), radius: configuration.isPressed ? 6 : 16, y: configuration.isPressed ? 2 : 8)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .saturation(isEnabled ? 1 : 0.3)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct RindButtonStyle: ButtonStyle {
    var tint: Color = .cream
    var compact = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.face(.textSemi, compact ? 14 : 16, relativeTo: .subheadline))
            .foregroundStyle(tint)
            .multilineTextAlignment(.center)
            .padding(.horizontal, compact ? 14 : 20)
            .padding(.vertical, compact ? 10 : 14)
            .frame(maxWidth: compact ? nil : .infinity)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.panelRaised.opacity(configuration.isPressed ? 0.95 : 0.7))
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(tint.opacity(0.28), lineWidth: 0.8)
                    }
            }
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct OrbButtonStyle: ButtonStyle {
    var tint: Color = .cream
    var size: CGFloat = 44
    var filled = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(filled ? Color.cellar : tint)
            .frame(width: size, height: size)
            .background {
                Circle()
                    .fill(filled ? AnyShapeStyle(LinearGradient(colors: [tint, tint.opacity(0.75)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.panelRaised.opacity(0.75)))
                    .overlay { Circle().strokeBorder(Color.cream.opacity(filled ? 0.35 : 0.16), lineWidth: 0.8) }
            }
            .shadow(color: filled ? tint.opacity(0.4) : .clear, radius: 10, y: 4)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? -0.04 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.62), value: configuration.isPressed)
    }
}

struct SegmentChip: View {
    let title: String
    let isOn: Bool
    var tint: Color = .satsuma
    var namespace: Namespace.ID?
    let action: () -> Void

    var body: some View {
        Button {
            SoundBoard.shared.play(.toggle)
            Haptics.select()
            action()
        } label: {
            Text(title)
                .font(.face(isOn ? .textBold : .textMedium, 14, relativeTo: .subheadline))
                .foregroundStyle(isOn ? Color.cellar : Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background {
                    if isOn {
                        Capsule(style: .continuous)
                            .fill(LinearGradient(colors: [tint, tint.opacity(0.78)], startPoint: .top, endPoint: .bottom))
                            .shadow(color: tint.opacity(0.45), radius: 8, y: 3)
                            .modifier(MatchedChip(namespace: namespace))
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle(scale: 0.94))
    }
}

private struct MatchedChip: ViewModifier {
    let namespace: Namespace.ID?

    func body(content: Content) -> some View {
        if let namespace {
            content.matchedGeometryEffect(id: "chip", in: namespace)
        } else {
            content
        }
    }
}

struct SegmentPlate<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String
    var tint: Color = .satsuma
    @Namespace private var space

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                SegmentChip(title: title(option), isOn: option == selection, tint: tint, namespace: space) {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
                        selection = option
                    }
                }
            }
        }
        .padding(4)
        .background {
            Capsule(style: .continuous)
                .fill(Color.cellar.opacity(0.55))
                .overlay { Capsule(style: .continuous).strokeBorder(Color.cream.opacity(0.08), lineWidth: 0.8) }
        }
    }
}
