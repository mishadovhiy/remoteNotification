//
//  Requestable.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

protocol Requestable: Codable {
    var isEmpty: Bool { get }
    static var path: String { get }
    static var type: URLSession.RequestType { get }
    associatedtype Response: Codable
}

protocol RequestableResponse: Codable {
    
}
