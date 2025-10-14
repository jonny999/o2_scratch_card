import SwiftUI

@Observable
final class ActivateCardViewModel: ActorSubscriptionType {
    let card: ScratchCard

    var cardState: ScratchCardState = .new
    var cardIdentifier: String?
    var isLoading: Bool = false
    var showError: Bool = false
    var errorMessage: String?
    var substribeId: UUID?
    var canActivate: Bool { cardState.canActivate }

    var title: String {
        switch cardState {
        case .scratched:
            return "Activate Card!"
        case .activated:
            return "Card activated!"
        case .failed:
            return "Failed to activate card!"
        default:
            return "Unknown card state"
        }
    }

    var titleColor: Color {
        switch cardState {
        case .scratched:
            return .blue
        case .activated:
            return .green
        case .failed:
            return .red
        default:
            return .secondary
        }
    }

    private let network: O2NetworkType = O2NetworkMock.shared

    init(card: ScratchCard) {
        self.card = card
        refresh()
        subscribe()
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

    func didTapActivate() {
        guard let id = cardIdentifier, !id.isEmpty else { return }
        isLoading = true
        Task {
            do {
                try await network.activateCard(card: card)
            } catch let error {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }

    func didDisappear() {
        unsubscribe()
    }
}
