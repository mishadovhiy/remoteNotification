//
//  UpdateUserRequest.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct UpdateUserRequest: Requestable {
    var password: String? = nil
    var user: User
    typealias Response = BoolResponse
    static var path: String { "users/update" }
    static var type: URLSession.RequestType { .update }
    var isEmpty: Bool { false }
}

struct LoginRequest: Requestable {
    var password: String = ""
    var user: User = .init()
    static var path: String { "users/login" }
    static var type: URLSession.RequestType { .post }
    var isEmpty: Bool {
        password.isEmpty || user.email.isEmpty
    }

    struct Response: RequestableResponse {
        let user: User?
        let ok: Bool?
        let message: String?
    }
}

struct CreateUserRequest: Requestable {
    var password: String = ""
    var user: User = .init(id: UUID().uuidString, notificationID: "", name: "", email: "")
    typealias Response = LoginRequest.Response
    static var path: String { "users/create" }
    static var type: URLSession.RequestType { .get }
    var isEmpty: Bool {
        password.isEmpty || user.email.isEmpty
    }
}
