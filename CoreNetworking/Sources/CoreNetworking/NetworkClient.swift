//
//  NetworkClient.swift
//  CoreNetworking
//
//  Created by karthik Ale on 7/26/26.
//

import Foundation

public struct NetworkClient: NetworkClientProtocol {
    let baseURL: String
    let tokenProvider: TokenProvider
    
    public init(baseURL: String, tokenProvider: TokenProvider) {
        self.baseURL = baseURL
        self.tokenProvider = tokenProvider
    }
    
    
    func makeRequest(for endpoint: Endpoint, token: String?) throws -> URLRequest{
        
        guard let url = URL(string: baseURL + endpoint.path) else{
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = try endpoint.bodyData()
        
        if endpoint.requiresAuth {
            guard let token else { throw NetworkError.missingToken }   // no wristband → don't send
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        // FTW-5: the key comes from SendMoneyViewModel; we only copy it onto the request.
        if case .sendMoney(_, _, let idempotencyKey) = endpoint {
            request.setValue(idempotencyKey.uuidString, forHTTPHeaderField: "Idempotency-Key")
        }
        return request                                                 // hand back the packed envelope
    }

    static func validate(_ response: URLResponse) throws {
        // G, split in two so each failure says what happened
        guard let http = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse                         // not an HTTP reply at all
        }
        guard (200...299).contains(http.statusCode) else {
            throw NetworkError.http(status: http.statusCode)           // e.g. 401, 500
        }
    }

    public func request<T: Decodable>(endpoint: Endpoint) async throws -> T {
        let token = endpoint.requiresAuth ? try await tokenProvider.accessToken() : nil
        let request = try makeRequest(for: endpoint, token: token)     // A–E now live here
        let (data, response) = try await URLSession.shared.data(for: request) // F stays
        try Self.validate(response)                                    // G now lives here
        return try JSONDecoder().decode(T.self, from: data)            // H stays
    }

}
