//
//  DemoNetworkClientTests.swift
//  walletAppTests
//
//  FTW-5: the fake server must not charge twice for the same idempotency key.
//

import XCTest
import CoreNetworking
import SharedModels
@testable import walletApp

final class DemoNetworkClientTests: XCTestCase {

    func test_sameKeyTwice_returnsSameTransaction() async throws {   // FTW-5 test 5
        let sut = DemoNetworkClient(latency: .zero)
        let key = UUID()
        let endpoint = Endpoint.sendMoney(amount: 50, recipientId: UUID(), idempotencyKey: key)

        let first: Transaction = try await sut.request(endpoint: endpoint)
        let second: Transaction = try await sut.request(endpoint: endpoint)

        XCTAssertEqual(first.id, second.id)
    }
    
    func test_timeoutThenRetry_returnSavedTransaction() async throws {
        let sut = DemoNetworkClient(latency: .zero, timeOutFirstSendMoney: true)
        let key = UUID()
        let endpoint = Endpoint.sendMoney(amount: 50, recipientId: UUID(), idempotencyKey: key)
        
        do {
            let _: Transaction = try await sut.request(endpoint: endpoint)
            XCTFail("Expected a timedout on the first call")
        }catch {
            XCTAssertEqual((error as? URLError)?.code, .timedOut)
        }
         
        let second: Transaction = try await sut.request(endpoint: endpoint)
        let third: Transaction = try await sut.request(endpoint: endpoint)
        
        XCTAssertEqual(second.id, third.id)
        
    }
}
