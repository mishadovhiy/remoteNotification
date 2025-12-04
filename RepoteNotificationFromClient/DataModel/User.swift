//
//  User.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct User: RequestableResponse {
    var id: String = UUID().uuidString
    var notificationID: String = ""
    var name: String = ""
    var email: String = ""
}
