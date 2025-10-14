import Foundation

protocol ActorSubscriptionType: AnyObject {
    var card: ScratchCard { get }
    var substribeId: UUID? { get set }

    func refresh()
    func unsubscribe()
    func subscribe()
}

extension ActorSubscriptionType {
    func unsubscribe() {
        Task { [weak self] in await self?.card.unsubscribe(self?.substribeId) }
    }
    func subscribe() {
        Task { substribeId = await card.subscribe { [weak self] in self?.refresh() } }
    }
}
