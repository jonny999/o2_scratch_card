import SwiftUI

@Observable
final class ScratchCardViewModel: ActorSubscriptionType {
    let card: ScratchCard
    var cardIdentifier: String?
    var cardState: ScratchCardState = .new
    var isLoading: Bool = false
    var showError: Bool = false
    var errorMessage: String?
    var substribeId: UUID?
    var canScratch: Bool { cardState.canScratch }

    var title: String { cardIdentifier ?? "Scratch Card" }

    private let network: O2NetworkType = O2Network.shared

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

    func didTapScratch() {
        isLoading = true
        Task {
            do {
                try await network.scratchCard(card: card)
            } catch {
                errorMessage = "Oops! Something went wrong. Please try again later."
                showError = true
            }
            isLoading = false
        }
    }

    func didDisappear() {
        network.cancelScratchTask()
        unsubscribe()
    }
}
