import SwiftUI

enum ScratchCardState {
    case new, scratched, activated, failed

    var canScratch: Bool { self == .new || self == .activated }
    var canActivate: Bool { self == .scratched || self == .failed }
}

enum ActivationError: LocalizedError, Equatable {
    case invalidResponse, invalidValue(Double)
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid activation response"
        case .invalidValue(let value):
            return "Invalid activation value \(value)"
        }
    }
}

actor ScratchCard {
    private var subscribers: [UUID: @Sendable () -> Void] = [:]
    private var _state: ScratchCardState = .new
    private var _identifier: String?
    private var _activationValue: Double?

    var state: ScratchCardState { _state }
    var identifier: String? { _identifier }

    func set(identifier: String?) async {
        guard let identifier = identifier, !identifier.isEmpty else { return }
        _identifier = identifier
        _state = .scratched
        notify()
    }

    func set(state: ScratchCardState) async {
        guard state != _state else { return }
        _state = state
        notify()
    }

    func set(response: O2Response?) async throws {
        guard let stringValue = response?.ios, let doubleValue = Double(stringValue) else {
            throw ActivationError.invalidResponse
        }
        _activationValue = doubleValue
        _state = doubleValue > 6.1 ? .activated : .failed
        notify()
        if case .failed = state {
            throw ActivationError.invalidValue(doubleValue)
        }
    }

    func subscribe(_ handler: @Sendable @escaping () -> Void) -> UUID {
        let id = UUID()
        subscribers[id] = handler
        return id
    }

    func unsubscribe(_ id: UUID?) {
        guard let id = id else { return }
        subscribers.removeValue(forKey: id)
    }

    private func notify() {
        for handler in subscribers.values {
            Task { await MainActor.run(body: handler) }
        }
    }
}
