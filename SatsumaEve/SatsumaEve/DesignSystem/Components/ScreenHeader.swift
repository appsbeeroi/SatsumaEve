import SwiftUI

struct ScreenHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    var eyebrowTint: Color = .satsuma
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(eyebrow)
                    .eyebrow(eyebrowTint)
                    .wrapping()
                Text(title)
                    .font(.display(32))
                    .foregroundStyle(Color.cream)
                    .wrapping()
            }
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(eyebrow: String, title: String, eyebrowTint: Color = .satsuma) {
        self.init(eyebrow: eyebrow, title: title, eyebrowTint: eyebrowTint) { EmptyView() }
    }
}

struct SheetHeader<Trailing: View>: View {
    let eyebrow: String
    let title: String
    var tint: Color = .satsuma
    let onClose: () -> Void
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        VStack(spacing: 12) {
            Capsule()
                .fill(Color.cream.opacity(0.25))
                .frame(width: 38, height: 5)
            HStack(alignment: .center, spacing: 14) {
                Button(action: onClose) {
                    Image(systemName: "chevron.down")
                }
                .buttonStyle(OrbButtonStyle(size: 40))
                VStack(alignment: .leading, spacing: 3) {
                    Text(eyebrow)
                        .eyebrow(tint)
                        .wrapping()
                    Text(title)
                        .font(.display(24))
                        .foregroundStyle(Color.cream)
                        .wrapping()
                }
                Spacer(minLength: 0)
                trailing()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

extension SheetHeader where Trailing == EmptyView {
    init(eyebrow: String, title: String, tint: Color = .satsuma, onClose: @escaping () -> Void) {
        self.init(eyebrow: eyebrow, title: title, tint: tint, onClose: onClose) { EmptyView() }
    }
}
