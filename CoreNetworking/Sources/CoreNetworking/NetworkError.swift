//
//  NetworkError.swift
//  CoreNetworking
//
//  Created by Karthik Ale on 11/22/26.
//


public enum NetworkError: Error, Equatable{
    case http(status: Int)     //served answered with a non 2xx stamp
    case invalidResponse       //the reply wasn't an http response at all
    case missingToken
}

