//
//  SendMessageRequest.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct SendMessageRequest: Requestable {
    let authorName: String
    let message: Message
    static var type: URLSession.RequestType { .post }

    static var path: String { "message/create" }
    var isEmpty: Bool { false }

    struct Response: RequestableResponse {
        let success: Bool
    }
}
