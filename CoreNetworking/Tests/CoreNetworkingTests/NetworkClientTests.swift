//
//  NetworkClientTests.swift
//  CoreNetworking
//
//  Created by Karthik Ale on 11/22/26.
//

import XCTest
@testable import CoreNetworking

struct StubTokenProvider: TokenProvider{
    func accessToken() async throws -> String? {
        "abc"
    }
}

final class NetworkClientTests: XCTestCase {
    
    let sut = NetworkClient(baseURL: "http://api.test", tokenProvider: StubTokenProvider())
    
    func test_makeRequest_authEndpoint_addsBearerHeader() throws {
        let request = try sut.makeRequest(for: .getWallet, token: "abc")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer abc")
    }
    
    func test_makeRequest_setsJSONContentType() throws {
        let request = try sut.makeRequest(for: .getWallet, token: "abc")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
    }
    
    func test_makeRequest_login_hasNoAuthorizationHeader() throws {
        
        let endpoint = Endpoint.login(email: "karthikale@gmail.com", password: "Secreat")
        let request = try sut.makeRequest(for: endpoint, token: "abc")
        XCTAssertNil(request.value(forHTTPHeaderField: "Autorization"))
    }
    
    func test_makeRequest_AuthEndpointWithoutToken_throwsMissingToken() throws {
        
        do {
            _ = try sut.makeRequest(for: .getWallet, token: nil)
            XCTFail("Expected missingToken")
        } catch{
            XCTAssertEqual(error as? NetworkError, .missingToken)
        }
    }
    
    func test_validate_status200_doesNotThrow() throws {
        
        let response = HTTPURLResponse(url: URL(string: "https://api.test")!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        
        XCTAssertNoThrow(try NetworkClient.validate(response))
    }
    
    func test_validate_status401_throws() throws{
        
        let response = HTTPURLResponse(url: URL(string: "https://api.test")!, statusCode: 401, httpVersion: nil, headerFields: nil)!
        
        do {
            try NetworkClient.validate(response)
            XCTFail("Expected http(status: 401)")
        }catch{
            XCTAssertEqual(error as? NetworkError, .http(status: 401))
        }
        
    }
    
    func test_http401_errorDescription_isSessionExpired() {
            
            let error = NetworkError.http(status: 401)
            XCTAssertEqual(error.errorDescription, "Your session has expired. Please log in again.")
    }
        
    func test_http503_errorDescription_isSomethingWrong(){
            
            let error = NetworkError.http(status: 503)
            XCTAssertEqual(error.errorDescription, "Something went wrong on our side. Please try again.")
    }
    
    func test_http401_localizedDescription_isWhatUserSees() {
        let error: Error = NetworkError.http(status: 401)
        XCTAssertEqual(error.localizedDescription, "Your session has expired. Please log in again.")
    }
    
    func test_makeRequest_SendMoney_buildBody() throws {
        
        let id = UUID()
        let amount = Decimal(string: "12.34")!
        
        let request = try sut.makeRequest(for: .sendMoney(amount: amount, recipientId: id, idempotencyKey: UUID()), token: "abc")
           
        let sent = try JSONDecoder().decode(SendMoneyBody.self, from: XCTUnwrap(request.httpBody))
        XCTAssertEqual(sent.recipientId, id)
        XCTAssertEqual(sent.amount, amount)
       }
    
    
    func test_makeRequest_SendMoney_setsIdempotencyKeyHeader() throws {
        let key = UUID()
        
        let request = try sut.makeRequest(for: .sendMoney(amount: 12, recipientId: UUID(), idempotencyKey: key), token: "abc")
        
        XCTAssertEqual(request.value(forHTTPHeaderField: "Idempotency-Key"), key.uuidString)
    }
}
