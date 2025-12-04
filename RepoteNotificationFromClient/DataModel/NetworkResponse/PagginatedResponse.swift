//
//  PagginatedResponse.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct PagginatedResponse: RequestableResponse {
    let offset: Int
    let totalPages: Int
    
    var needFetch: Bool {
        offset < totalPages
    }
}
