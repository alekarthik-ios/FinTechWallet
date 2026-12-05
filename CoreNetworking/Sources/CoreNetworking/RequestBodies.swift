//
//  RequestBodies.swift
//  CoreNetworking
//
//  Created by karthik ale on 12/4/26.
//

import Foundation

struct SendMoneyBody: Codable {
    let amount: Decimal
    let recipientId: UUID
}

struct LoginBody: Codable {
    let email: String
    let password: String
}
