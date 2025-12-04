//
//  ErrorResponse.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct ErrorResponse: RequestableResponse {
    let message: String?
    
    var error: NSError? {
        if let message {
            return .init(domain: message, code: -1)
        }
        return nil
    }
}
