import SwiftUI

struct O2Response: Codable {
    let ios: String
    var isSuccess: Bool {
        guard !ios.isEmpty, let value = Double(ios) else { return false }
        return value > 6.1
    }
}

protocol O2NetworkType {
    static var shared: O2NetworkType { get }
    func activateCard(card: ScratchCard) async throws
    func scratchCard(card: ScratchCard) async throws
    func cancelScratchTask()
    func debugLog(_ message: String)
}

extension O2NetworkType {
    func debugLog(_ message: String) {
#if DEBUG
        print("O2Network Error: \(message)")
#endif
    }
}

final class O2NetworkMock: O2NetworkType {
    static let shared: O2NetworkType = O2NetworkMock()
    private init() { /* Singleton */ }

    func activateCard(card: ScratchCard) async throws {
        try await Task.sleep(nanoseconds: 2_000_000_000)
        let result = O2Response(ios: "\(Double.random(in: 0...10))")
        return try await card.set(response: result)
    }

    func scratchCard(card: ScratchCard) async throws {
        let response = Int.random(in: 0...10)
        guard response < 6 else { throw URLError(.badServerResponse) }
        await card.set(identifier: UUID().uuidString)
    }

    func cancelScratchTask() { /* NO-OP */ }
}

enum O2ActivationError: Error { case invalidResponse, invalidValue }

final class O2Network: O2NetworkType {
    static let shared: O2NetworkType = O2Network()
    var scratchTask: Task<String?, Error>? = nil
    let baseUrl = "https://api.o2.sk/version"

    private init() { /* Singleton */ }

    func activateCard(card: ScratchCard) async throws {
        guard var components = URLComponents(string: baseUrl),
              let identifier = await card.identifier else { throw URLError(.badURL) }

        components.queryItems = [URLQueryItem(name: "parameter", value: identifier)]

        guard let url = components.url else { throw URLError(.badURL) }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                debugLog(response.debugDescription)
                throw URLError(.badServerResponse)
            }
            let result = try JSONDecoder().decode(O2Response.self, from: data)
            try await card.set(response: result)
        } catch let error {
            debugLog(error.localizedDescription)
            throw error
        }
    }

    func scratchCard(card: ScratchCard) async throws {
        scratchTask?.cancel()
        do {
            scratchTask = Task {
                try await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { return nil }
                return UUID().uuidString
            }
            let identifier = try await scratchTask?.value
            await card.set(identifier: identifier)
        } catch let error {
            debugLog(error.localizedDescription)
            throw error
        }
    }

    func cancelScratchTask() {
        scratchTask?.cancel()
    }
}
