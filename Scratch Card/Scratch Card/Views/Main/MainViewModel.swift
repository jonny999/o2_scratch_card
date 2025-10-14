import SwiftUI

@Observable
final class MainViewModel: ActorSubscriptionType {
    private(set) var card = ScratchCard()

    var substribeId: UUID?

    var cardState: ScratchCardState = .new
    var cardIdentifier: String?

    var canScratch: Bool { cardState.canScratch }
    var canActivate: Bool { cardState.canActivate }

    var caption: String {
        switch cardState {
        case .new:
            return "Scratch the card"
        case .scratched:
            return "Activate the card"
        case .activated:
            return "Card activated!"
        case .failed:
            return "Card activation failed!"
        }
    }

    var captionColor: Color {
        switch cardState {
        case .new:
            return .secondary
        case .scratched:
            return .blue
        case .activated:
            return .green
        case .failed:
            return .red
        }
    }

    var title: String { cardIdentifier ?? "Unscratched code" }

    init() {
        refresh()
        subscribe()
    }

    deinit {
        unsubscribe()
    }

    func refresh() {
        Task {
            let state = await card.state
            let id = await card.identifier
            await MainActor.run {
                self.cardState = state
                self.cardIdentifier = id
            }
        }
    }
}
