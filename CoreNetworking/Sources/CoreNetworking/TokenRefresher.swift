//
//  TokenRefresher.swift
//  FeatureSendMoney
//
//  Created by Karthik Ale on 12/12/26.
//

import Foundation


public actor TokenRefresher {
    private var refreshTask: Task<String, Error>?
    private let refresh: @Sendable () async throws -> String
    
    public init(refresh: @escaping @Sendable () async throws -> String) {
        self.refresh = refresh
    }
    
    public func refreshedToken() async throws -> String {
        
        if let refreshTask {                            //sign up
            return try await refreshTask.value
        }
        let task = Task{ try await refresh() }           //start brewing token
        refreshTask = task                              //hang sign before waiting
        defer { refreshTask = nil }                     // take it donw when done, nil
        return try await task.value                     // now wait
    }
    
}
