//
//  MockSendMoneyRepository.swift
//  FeatureSendMoney
//
//  Created by Karthik Ale on 8/15/26.
//

import Foundation
import SharedModels
import FeatureSendMoney


final class MockSendMoneyRepository: SendMoneyRepositoryProtocol, @unchecked Sendable {
    
    var transactionToReturn: Transaction?
    var errorToThrow: Error?
    
    func sendMoney(amount: Decimal, recipientId: String, authToken: String, idempotencyKey: UUID) async throws -> Transaction {
        if let errorToThrow = errorToThrow {
            throw errorToThrow
        }
        guard let transactionToReturn else { throw MockNotConfigured() }
        return transactionToReturn
    }
    
    
    
    
}
