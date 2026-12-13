//
//  TokenRefresherTests.swift
//  FeatureSendMoney
//
//  Created by Karthik Ale on 12/12/26.
//

import XCTest
@testable import CoreNetworking

actor RefreshCounter {
    var count = 0
    
    func increment() {
        count += 1
    }
}


final class TokenRefresherTests:XCTestCase {
    
    func test_fiveConcurrentCalls_refreshOnlyOnce() async throws {
        
        let counter = RefreshCounter()
        let sut = TokenRefresher(refresh: {
            await counter.increment()
            try await Task.sleep(for: .milliseconds(100))    //brewing
            return "new-token"
        })
        
        let Tokens = try await withThrowingTaskGroup(of: String.self) { group in
            for _ in 1...5 {
                group.addTask{ try await sut.refreshedToken() }     //launch phase
            }
            
            var results: [String] = []
            for try await token in group {
                results.append(token)
            }
            return results
        }
        
        let count = await counter.count
        XCTAssertEqual(count, 1)
        XCTAssertEqual(Tokens, Array(repeating: "new-token", count: 5))
    }
    
}

