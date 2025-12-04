//
//  DataBase.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import Foundation

struct DataBase: Codable {
    var user: User? = nil
    var locations: [Location]? = []
    
    struct Location: Codable {
        let lat: Double
        let long: Double
        let date: Date
    }
}
