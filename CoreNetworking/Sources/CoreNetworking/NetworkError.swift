//
//  NetworkError.swift
//  CoreNetworking
//
//  Created by Karthik Ale on 11/22/26.
//

import Foundation
public enum NetworkError: Error, Equatable, LocalizedError{
    case http(status: Int)     //served answered with a non 2xx stamp
    case invalidResponse       //the reply wasn't an http response at all
    case missingToken
    
    public var errorDescription: String? {
            switch self {
            case .http(status: 401):
                return "Your session has expired. Please log in again."
            case .http(let status) where (500...599).contains(status):
                return "Something went wrong on our side. Please try again."
            case .http:                                                  
                return "We couldn't complete your request. Please try again."
            case .invalidResponse:
                return "We got an unexpected response. Please try again."
            case .missingToken:
                return "Please log in to continue."
            }
        }
}

