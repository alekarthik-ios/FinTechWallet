//
//  SendMoneyViewModel.swift
//  FeatureSendMoney
//
//  Created by Karthik Ale on 8/9/26.
//

import Foundation
import Combine

@MainActor
public final class SendMoneyViewModel: ObservableObject {
    
    public enum SendState {
        case idle
        case sending
        case success
        case failure(String)
    }
    
    let sendMoneyUseCase: SendMoneyUseCaseProtocol
    
    public init(sendMoneyUseCase: SendMoneyUseCaseProtocol) {
        self.sendMoneyUseCase = sendMoneyUseCase
    }
    
    @Published public var amount: String = "" {
        didSet { if amount != oldValue { idempotencyKey = nil } }        // edited → a new payment
    }
    @Published public var recipientId: String = "" {
        didSet { if recipientId != oldValue { idempotencyKey = nil } }   // edited → a new payment
    }
    @Published public var state: SendState = .idle
    public var onBackTapped: (() -> Void)?

    /// FTW-5: one key per payment. Created on the first Send, reused on retry,
    /// cleared on success or when the amount or recipient changes.
    /// Only this ViewModel creates or changes it.
    private(set) var idempotencyKey: UUID?

    static let unconfirmedPaymentMessage = "We couldn't confirm your payment. Try again."
    
    public var isSending: Bool {
        if case .sending = state {return true}else {
        return false
        }
    }
    
    public func sendMoney() async {
        
        guard !isSending else {return}
        
        guard amount.wholeMatch(of: /\d+(\.\d{1,2})?/) != nil,
            let amountValue = Decimal(string: amount), amountValue > 0 else {
            state = .failure("Please enter a valid amount")             //fires a rebuild
            return
        }
        
        let key = idempotencyKey ?? UUID()      // reuse the key when retrying the same payment
        idempotencyKey = key
        
        self.state = .sending                   //fires a rebuild
        
        do {
            _ = try await sendMoneyUseCase.execute(amount: amountValue, recipientId: recipientId, idempotencyKey: key)
            idempotencyKey = nil                // paid → the next Send is a new payment
            state = .success
        } catch is URLError {
            // Timeout or network error: the server may have charged. Keep the key so Try again is safe.
            state = .failure(Self.unconfirmedPaymentMessage)
        } catch {
            state = .failure(error.localizedDescription)   // key kept on any failure
        }
        
    }
    
}
