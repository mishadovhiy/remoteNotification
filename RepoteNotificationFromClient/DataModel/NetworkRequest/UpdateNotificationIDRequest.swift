//
//  UpdateNotificationID.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import Foundation

struct UpdateNotificationIDRequest: Requestable {
    typealias Response = BoolResponse
    
    static var path: String { "notificationIDs/create" }
    
    static var type: URLSession.RequestType { .get }
    var isEmpty: Bool { false }

    let notificationID: String
    let deviceIdentifier: String
    let userID: String
}
