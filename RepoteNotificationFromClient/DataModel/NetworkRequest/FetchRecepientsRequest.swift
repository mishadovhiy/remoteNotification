//
//  FetchRecepientsRequest.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct FetchRecepientsRequest: Requestable {
    static var path: String { "message/recepients" }
    static var type: URLSession.RequestType { .get }
    typealias Response = ResponseData
    var isEmpty: Bool { false }

    //send my user
    let userID: String
    var offset: Int = 0
    
    struct ResponseData: Codable {
        let page: PagginatedResponse?
        let messages: [ResponseItem]
        
        struct ResponseItem: Codable {
            let lastMessage: Message
        }
    }
}
