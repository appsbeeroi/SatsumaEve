import SwiftUI

struct JuiceReveal: ViewModifier {
    let progress: CGFloat
    let origin: UnitPoint

    func body(content: Content) -> some View {
        content
            .mask {
                GeometryReader { proxy in
                    let reach = hypot(proxy.size.width, proxy.size.height) * 1.15
                    Circle()
                        .frame(width: reach * 2 * progress + 1, height: reach * 2 * progress + 1)
                        .position(x: proxy.size.width * origin.x, y: proxy.size.height * origin.y)
                }
                .ignoresSafeArea()
            }
            .scaleEffect(0.92 + 0.08 * progress, anchor: origin)
    }
}

struct RindFade: ViewModifier {
    let progress: CGFloat
    let forward: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(1 - 0.06 * progress)
            .rotationEffect(.degrees(Double(forward ? -3 : 3) * progress), anchor: .bottom)
            .offset(x: (forward ? -24 : 24) * progress)
            .blur(radius: 5 * progress)
            .opacity(1 - progress)
    }
}

extension JuiceReveal {
    static func transition(origin: UnitPoint, forward: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .modifier(active: JuiceReveal(progress: 0, origin: origin), identity: JuiceReveal(progress: 1, origin: origin)),
            removal: .modifier(active: RindFade(progress: 1, forward: forward), identity: RindFade(progress: 0, forward: forward))
        )
    }
}
