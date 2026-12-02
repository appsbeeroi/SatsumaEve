import SwiftUI

@Observable
final class PrivacyPolicyViewModel: Identifiable {
    let id = UUID()
    let url = URL(string: "https://adreston.com/privacy/policy")
    var progress: Double = 0
    var isLoading = true
    var failure: String?
    var reloadToken = 0
    var host: String { url?.host() ?? "" }

    func began() {
        withAnimation(.easeOut(duration: 0.2)) {
            isLoading = true
            failure = nil
        }
    }

    func update(_ value: Double) {
        withAnimation(.easeOut(duration: 0.25)) {
            progress = value
        }
    }

    func finished() {
        withAnimation(.easeOut(duration: 0.35)) {
            isLoading = false
            progress = 1
        }
    }

    func failed(_ error: Error) {
        let code = (error as NSError).code
        guard code != NSURLErrorCancelled else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            isLoading = false
            failure = code == NSURLErrorNotConnectedToInternet
                ? "This phone is offline. The policy opens as soon as it is back online."
                : "The page did not open. Check the connection and try once more."
        }
        Haptics.warning()
    }

    func reload() {
        SoundBoard.shared.play(.tap)
        progress = 0
        failure = nil
        isLoading = true
        reloadToken += 1
    }
}
