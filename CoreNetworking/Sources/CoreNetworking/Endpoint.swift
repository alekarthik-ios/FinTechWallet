//
//  Endpoint.swift
//  CoreNetworking
//
//  Created by karthik Ale on 7/26/26.
//
import Foundation

public enum Endpoint: Sendable
{
    case login (email: String, password: String)
    case getWallet
    case sendMoney (amount: Decimal, recipientId: UUID, idempotencyKey: UUID)
    case getTransactions
    
    
    public var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .getWallet:
            return "/wallet/balance"
        case .sendMoney:
            return "/send-money"
        case .getTransactions:
            return "/transactions"
        
        }
        
    }
    
    public var method: String {
        switch self {
        case .login:
            return "POST"
        case .getWallet:
            return "GET"
        case .sendMoney:
            return "POST"
        case .getTransactions:
            return "GET"
        }
    }
    
    func bodyData() throws -> Data?{
        switch self{
        case .login(let email, let password):
            return try JSONEncoder().encode(LoginBody(email: email, password: password))
        case .sendMoney(let amount, let recipientId, _):
            return try JSONEncoder().encode(SendMoneyBody(amount: amount, recipientId: recipientId))
        case .getWallet, .getTransactions:
            return nil
        }
    }
    
    public var requiresAuth: Bool {
        switch self {
        case .login:
            return false
        case .getWallet, .sendMoney, .getTransactions:
            return true
        }
    }
}
