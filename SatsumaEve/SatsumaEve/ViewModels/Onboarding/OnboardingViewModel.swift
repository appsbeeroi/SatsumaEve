import SwiftUI

@Observable
final class OnboardingViewModel {
    struct Step: Identifiable {
        let id: Int
        let eyebrow: String
        let title: String
        let message: String
    }

    private let store = PourStore.shared

    var index = 0
    var tableName = ""
    var hostName = ""
    var isBouncing = false

    let steps: [Step] = [
        Step(
            id: 0,
            eyebrow: "One touch, one piece",
            title: "Aim the sleeve along the far edge",
            message: "Slide your finger to move the crate or the sleeve. Each touch lets one satsuma go, and it rolls where the table sends it."
        ),
        Step(
            id: 1,
            eyebrow: "Exactly the norm",
            title: "Land the norm, keep the rim dry",
            message: "Every bowl asks for an exact number. A piece that rolls over the rim stays in the gutter and uses up the spill limit."
        ),
        Step(
            id: 2,
            eyebrow: "Stars and the tally",
            title: "Name the table before the guests come",
            message: "No spills and time to spare earn more stars. Every sealed bowl stays in the Tally on this phone."
        ),
    ]

    var step: Step { steps[index] }

    var isLast: Bool { index == steps.count - 1 }

    var canContinue: Bool {
        !isLast || (!tableName.trimmingCharacters(in: .whitespaces).isEmpty && !hostName.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var buttonTitle: String {
        isLast ? "Set the table" : "Next"
    }

    var missingLine: String? {
        guard isLast, !canContinue else { return nil }
        return "Both names are needed to set the table"
    }

    func next(onFinish: () -> Void) {
        SoundBoard.shared.play(.tap)
        Haptics.tap()
        guard isLast else {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
                index += 1
            }
            return
        }
        guard canContinue else { return }
        let table = tableName.trimmingCharacters(in: .whitespaces)
        let host = hostName.trimmingCharacters(in: .whitespaces)
        store.updateHouse {
            $0.tableName = table
            $0.hostName = host
            $0.midnightLine = "\(host) keeps the bowl full until midnight"
            $0.isOnboarded = true
        }
        SoundBoard.shared.play(.seal)
        Haptics.success()
        onFinish()
    }

    func back() {
        guard index > 0 else { return }
        SoundBoard.shared.play(.tap)
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            index -= 1
        }
    }

    func jump(to step: Int) {
        guard step != index else { return }
        SoundBoard.shared.play(.toggle)
        withAnimation(.spring(response: 0.55, dampingFraction: 0.82)) {
            index = step
        }
    }

    func startBounce() {
        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
            isBouncing = true
        }
    }
}
