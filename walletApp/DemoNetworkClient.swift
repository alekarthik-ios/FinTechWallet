//
//  DemoNetworkClient.swift
//  walletApp
//
//  Created by Karthik Ale on 8/8/26.
//


import Foundation
import CoreNetworking
import SharedModels

/// Fake server for the demo app.
///
/// FTW-5: it keeps a notebook of `[idempotencyKey: Transaction]`, so it holds state
/// across calls. It is an actor so concurrent calls can't race on that state.
actor DemoNetworkClient: NetworkClientProtocol {
    
    private let latency: Duration
    private var timeOutNextSendMoney: Bool
    private var notebook: [UUID: Transaction] = [:]
    
    /// - Parameters:
    ///   - latency: how long each fake request takes.
    ///   - timeOutFirstSendMoney: when true, the first new Send Money is saved, THEN times out.
    init(latency: Duration = .seconds(3), timeOutFirstSendMoney: Bool = false) {
        self.latency = latency
        self.timeOutNextSendMoney = timeOutFirstSendMoney
    }
    
    nonisolated func request<T: Decodable>(endpoint: Endpoint) async throws -> T
    {
        try await Task.sleep(for: latency)
       switch endpoint {
       case .login:
           let token = AuthToken(
                userId: "1",
                accessToken: "demo-token",
                expiryDate: Date()
           )
           
           return try Self.cast(token)
           
       case .getWallet:
           let wallet = Wallet(
            userId: "1",
            balance: 143.20,
            currency: "USD"
           )
           
           return try Self.cast(wallet)
           
       case .sendMoney(_, _, let idempotencyKey):
           let transaction = try await sendMoney(idempotencyKey: idempotencyKey)
           return try Self.cast(transaction)
           
       case .getTransactions:
           let transactions: [Transaction] = [
               Transaction(id: UUID(), amount: 10.00, recipient: "Karthikale", status: .completed, timestamp: Date()),
               Transaction(id: UUID(), amount: 25.50, recipient: "Amazon", status: .pending, timestamp: Date()),
               Transaction(id: UUID(), amount: 500.00, recipient: "Deposit", status: .pending, timestamp: Date())
           ]
           return try Self.cast(transactions)
        }
    }
    
    /// A known key returns the saved transaction and charges nothing new.
    private func sendMoney(idempotencyKey: UUID) throws -> Transaction {
        if let saved = notebook[idempotencyKey] {
            return saved
        }
        let transaction = Transaction(
            id: UUID(),
            amount: 10.00,
            recipient: "demo-user",
            status: .completed,
            timestamp: Date()
        )
        notebook[idempotencyKey] = transaction          // charge is saved first...
        if timeOutNextSendMoney {
            timeOutNextSendMoney = false
            throw URLError(.timedOut)                   // ...then the response is "lost"
        }
        return transaction
    }
    
    private static func cast<Value, T>(_ value: Value) throws -> T {
        guard let typed = value as? T else { throw NetworkError.invalidResponse }
        return typed
    }
}
