//
//  Message.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct Message: Codable, Equatable {
    let text: String
    let authorUserID: String
    let recipientUserID: String
    let createdAt: String
    
    var date: Date {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: createdAt) {
            return date
        } else {
            return .init()
        }
    }
}
