//
//  TokenProvider.swift
//  CoreNetworking
//
//  Created by Karthik Ale on 11/22/26.
//


public protocol TokenProvider: Sendable{
    func accessToken() async throws -> String?
}
