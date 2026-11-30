//
//  KeychainTokenProvider.swift
//  walletApp
//
//  Created by Karthik Ale on 11/29/26.
//

import CoreNetworking
import CoreStorage
import SharedModels
import Foundation

struct KeychainTokenProvider: TokenProvider {
    let keychain: KeychainServiceProtocol
    
    func accessToken() async throws -> String? {
        guard let data = try keychain.read(forKey: "authToken") else { return nil}
        return try JSONDecoder().decode(AuthToken.self, from: data).accessToken
    }
    
    
}
