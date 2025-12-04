//
//  UserRequest.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct FetchUserRequest: Requestable {
    static var path: String { "users/list" }
    static var type: URLSession.RequestType { .get }
    let id: [String]

    var isEmpty: Bool {
        id.isEmpty
    }
    typealias Response = [User]
}

struct SearchUserRequest: Requestable {
    static var path: String { "users/search" }
    static var type: URLSession.RequestType { .get }
    let id: [String]

    var isEmpty: Bool {
        id.isEmpty
    }
    typealias Response = [User]
}
