//
//  FetchMessageListRequest.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct FetchMessageListRequest: Requestable {
    static var type: URLSession.RequestType { .get }
    static var path: String { "message/list" }
    var isEmpty: Bool { false }

    let id: [String]
    var offset: Int = 0
    struct Response: RequestableResponse {
        let messages: [Message]
        let total: Int
    }

}
