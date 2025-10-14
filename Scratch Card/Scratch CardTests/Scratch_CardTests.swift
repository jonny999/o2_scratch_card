//
//  Scratch_CardTests.swift
//  Scratch CardTests
//
//  Created by Jan Handzus on 14/10/2025.
//

import XCTest
@testable import Scratch_Card

final class Scratch_CardTests: XCTestCase {

    func testCardState() async throws {
        let card = ScratchCard()
        var state = await card.state
        XCTAssertEqual(state, .new)

        await card.set(identifier: nil)
        state = await card.state
        XCTAssertEqual(state, .new)

        await card.set(identifier: UUID().uuidString)
        state = await card.state
        XCTAssertEqual(state, .scratched)

        try? await card.set(response: O2Response(ios: "6.1000000001"))
        state = await card.state
        XCTAssertEqual(state, .activated)
    }

    func testCardStateEnum() {
        XCTAssertEqual(ScratchCardState.activated.canScratch, true)
        XCTAssertEqual(ScratchCardState.new.canScratch, true)
        XCTAssertEqual(ScratchCardState.failed.canScratch, false)
        XCTAssertEqual(ScratchCardState.scratched.canScratch, false)

        XCTAssertEqual(ScratchCardState.activated.canActivate, false)
        XCTAssertEqual(ScratchCardState.new.canActivate, false)
        XCTAssertEqual(ScratchCardState.failed.canActivate, true)
        XCTAssertEqual(ScratchCardState.scratched.canActivate, true)
    }

    func testCardSetResponseThrows() async {
        let card = ScratchCard()
        await card.set(identifier: UUID().uuidString)
        var value = 6.09999999
        var response = O2Response(ios: "\(value)")

        do {
            try await card.set(response: response)
            XCTFail("Expected error but no error was thrown")
        } catch let error as ActivationError {
            XCTAssertEqual(error, ActivationError.invalidValue(value))
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }

        value = -1.0
        response = O2Response(ios: "\(value)")
        do {
            try await card.set(response: response)
            XCTFail("Expected error but no error was thrown")
        } catch let error as ActivationError {
            XCTAssertEqual(error, ActivationError.invalidValue(value))
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }

        value = 0.0
        response = O2Response(ios: "\(value)")
        do {
            try await card.set(response: response)
            XCTFail("Expected error but no error was thrown")
        } catch let error as ActivationError {
            XCTAssertEqual(error, ActivationError.invalidValue(value))
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }

        response = O2Response(ios: "")
        do {
            try await card.set(response: response)
            XCTFail("Expected error but no error was thrown")
        } catch let error as ActivationError {
            XCTAssertEqual(error, ActivationError.invalidResponse)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }

        response = O2Response(ios: "10 random text")
        do {
            try await card.set(response: response)
            XCTFail("Expected error but no error was thrown")
        } catch let error as ActivationError {
            XCTAssertEqual(error, ActivationError.invalidResponse)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
}
