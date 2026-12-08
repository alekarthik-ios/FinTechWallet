//
//  MockSendMoneyUseCase.swift
//  FeatureSendMoney
//
//  Created by karthik Ale on 9/12/26.
//

import Foundation
import SharedModels
@testable import FeatureSendMoney

struct MockNotConfigured: Error{}

@MainActor
final class MockSendMoneyUseCase: SendMoneyUseCaseProtocol, @unchecked Sendable {     //Safe to send
    
    var resultToreturn: Transaction?
    var errorToReturn: Error?
    var failFirstCall = false    //throws timeout on first call only
    var delay: Duration = .zero
    
    var executeCallCount = 0
    var captureAmount: Decimal?
    var captureRecipient: String?
    var receivedkeys: [UUID] = []
    
    func execute(amount: Decimal, recipientId: String, idempotencyKey: UUID) async throws -> Transaction {
        executeCallCount += 1
        captureAmount = amount
        captureRecipient = recipientId
        receivedkeys.append(idempotencyKey)
        
        try await Task.sleep(for: delay)        // simulate a slow network
        
        if failFirstCall && executeCallCount == 1 {
            throw URLError(.timedOut)
        }
        
        if let errorToReturn = errorToReturn {
            throw errorToReturn
        }
        
        guard let result = resultToreturn else { throw MockNotConfigured() }
        return result
    }
}


