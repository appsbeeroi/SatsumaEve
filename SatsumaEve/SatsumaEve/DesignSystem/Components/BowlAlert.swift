import SwiftUI

struct BowlAlertCard: View {
    let content: AlertContent
    let onDismiss: () -> Void
    @State private var appeared = false

    var body: some View {
        ZStack {
            scrim
            card
                .scaleEffect(appeared ? 1 : 0.82, anchor: .bottom)
                .offset(y: appeared ? 0 : 40)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.46, dampingFraction: 0.72)) {
                appeared = true
            }
        }
    }

    private var scrim: some View {
        Color.cellar.opacity(0.74)
            .background(.ultraThinMaterial.opacity(0.35))
            .ignoresSafeArea()
            .onTapGesture {}
    }

    private var card: some View {
        VStack(spacing: 0) {
            ornament
            texts
            actions
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 26)
        .background { bowlShape }
        .padding(.horizontal, 26)
    }

    private var bowlShape: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 90, bottomTrailingRadius: 90, topTrailingRadius: 30, style: .continuous)
        return shape
            .fill(LinearGradient(colors: [Color.panelRaised, Color.panel, Color.wine], startPoint: .top, endPoint: .bottom))
            .overlay(alignment: .top) {
                Capsule()
                    .fill(LinearGradient(colors: [Color.goldSoft, accent, Color.gold.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 3)
                    .padding(.horizontal, 22)
                    .offset(y: -1)
            }
            .overlay {
                shape.strokeBorder(LinearGradient(colors: [accent.opacity(0.55), Color.cream.opacity(0.04)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
            .shadow(color: accent.opacity(0.32), radius: 34, y: 18)
    }

    private var ornament: some View {
        Image(ornamentImage)
            .resizable()
            .scaledToFit()
            .frame(width: 64, height: 64)
            .shadow(color: accent.opacity(0.55), radius: 14)
            .offset(y: -30)
            .padding(.bottom, -14)
    }

    private var texts: some View {
        VStack(spacing: 10) {
            Text(content.title)
                .font(.face(.display, 24, relativeTo: .title3))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wrapping()
            Text(content.message)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wrapping()
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 22)
    }

    @ViewBuilder
    private var actions: some View {
        if content.actions.count == 2 {
            HStack(spacing: 6) {
                halfButton(content.actions[0], leading: true)
                halfButton(content.actions[1], leading: false)
            }
            .padding(.horizontal, 8)
        } else {
            VStack(spacing: 8) {
                ForEach(Array(content.actions.enumerated()), id: \.offset) { _, action in
                    fullButton(action)
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private func halfButton(_ action: AlertAction, leading: Bool) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: leading ? 28 : 8,
            bottomLeadingRadius: leading ? 28 : 8,
            bottomTrailingRadius: leading ? 8 : 28,
            topTrailingRadius: leading ? 8 : 28,
            style: .continuous
        )
        return Button {
            run(action)
        } label: {
            Text(action.title)
                .font(.face(.textBold, 15, relativeTo: .headline))
                .foregroundStyle(ink(action.role))
                .multilineTextAlignment(.center)
                .wrapping()
                .padding(.vertical, 16)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background {
                    shape.fill(fill(action.role))
                        .overlay { shape.strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8) }
                }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private func fullButton(_ action: AlertAction) -> some View {
        Button {
            run(action)
        } label: {
            Text(action.title)
                .font(.face(.textBold, 15, relativeTo: .headline))
                .foregroundStyle(ink(action.role))
                .multilineTextAlignment(.center)
                .wrapping()
                .padding(.vertical, 15)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .background {
                    Capsule(style: .continuous).fill(fill(action.role))
                }
        }
        .buttonStyle(PressableStyle(scale: 0.95))
    }

    private func run(_ action: AlertAction) {
        SoundBoard.shared.play(.tap)
        Haptics.tap()
        onDismiss()
        action.handler()
    }

    private func fill(_ role: AlertAction.Role) -> AnyShapeStyle {
        switch role {
        case .primary: AnyShapeStyle(LinearGradient(colors: [Color.satsuma, Color.flame], startPoint: .top, endPoint: .bottom))
        case .destructive: AnyShapeStyle(LinearGradient(colors: [Color.flame, Color.cherry], startPoint: .top, endPoint: .bottom))
        case .quiet: AnyShapeStyle(Color.cellar.opacity(0.6))
        }
    }

    private func ink(_ role: AlertAction.Role) -> Color {
        switch role {
        case .primary: .cellar
        case .destructive: .cream
        case .quiet: .creamDim
        }
    }

    private var accent: Color {
        switch content.mood {
        case .festive: .gold
        case .warning: .flame
        case .sealed: .satsuma
        }
    }

    private var ornamentImage: ImageResource {
        switch content.mood {
        case .festive: .bell
        case .warning: .waxSeal
        case .sealed: .fruitSatsuma
        }
    }
}

struct BowlAlertModifier: ViewModifier {
    @Binding var content: AlertContent?

    func body(content view: Content) -> some View {
        view.overlay {
            if let alert = content {
                BowlAlertCard(content: alert) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        content = nil
                    }
                }
                .id(alert.id)
                .transition(.opacity)
                .zIndex(20)
            }
        }
    }
}

extension View {
    func bowlAlert(_ content: Binding<AlertContent?>) -> some View {
        modifier(BowlAlertModifier(content: content))
    }
}
