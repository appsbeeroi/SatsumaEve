import SwiftUI

@Observable
final class PrivacyPolicyViewModel: Identifiable {
    let id = UUID()
    let url = URL(string: "https://adreston.com/privacy/policy")
    let glass = ZestGlass(backdrop: .clear)
    var host: String { url?.host() ?? "" }

    var progress: Double { glass.fraction }

    var isLoading: Bool {
        !glass.settled && !glass.failed
    }

    var failure: String? {
        glass.failed ? "The page did not open. Check the connection and try once more." : nil
    }

    func open() {
        guard let url else { return }
        glass.open(url)
    }

    func reload() {
        SoundBoard.shared.play(.tap)
        open()
    }
}
