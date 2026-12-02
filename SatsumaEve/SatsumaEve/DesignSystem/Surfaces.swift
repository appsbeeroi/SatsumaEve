import SwiftUI

struct GlassPlate: ViewModifier {
    var radius: CGFloat = 24
    var tint: Color = .panel
    var glow: Color?

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(LinearGradient(colors: [tint.opacity(0.78), tint.opacity(0.92)], startPoint: .top, endPoint: .bottom))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.cream.opacity(0.2), (glow ?? .goldSoft).opacity(0.1), Color.cream.opacity(0.03)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            }
            .shadow(color: (glow ?? .cellar).opacity(glow == nil ? 0.5 : 0.3), radius: 18, y: 10)
    }
}

extension View {
    func plate(radius: CGFloat = 24, tint: Color = .panel, glow: Color? = nil) -> some View {
        modifier(GlassPlate(radius: radius, tint: tint, glow: glow))
    }

    func screenBackground(_ resource: ImageResource = .backgroundMain) -> some View {
        background {
            Image(resource)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }

    func wineSheet() -> some View {
        presentationBackground {
            Image(.backgroundSheet)
                .resizable()
                .scaledToFill()
        }
        .presentationCornerRadius(36)
        .presentationDragIndicator(.hidden)
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct Hairline: View {
    var color: Color = .cream

    var body: some View {
        Rectangle()
            .fill(LinearGradient(colors: [color.opacity(0), color.opacity(0.18), color.opacity(0)], startPoint: .leading, endPoint: .trailing))
            .frame(height: 0.8)
    }
}
