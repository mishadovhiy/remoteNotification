//
//  BoolResponse.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import Foundation

struct BoolResponse: RequestableResponse {
    var ok: Bool {
        message?.isEmpty ?? true
    }
    let message: String?
}
