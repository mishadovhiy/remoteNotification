//
//  RepoteNotificationFromClientApp.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 01.09.2025.
//

import SwiftUI
import UIKit
import Combine

@main
struct RepoteNotificationFromClientApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject var db: LocalDataBaseManager = .init()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(db)
                
        }
        .onChange(of: appDelegate.notificationsToken) { newValue in
            Task {
                guard let userID = db.db.user else {
                    print("nouser")
                    return
                }
                let request = UpdateNotificationIDRequest(notificationID: newValue, deviceIdentifier: UIDevice().identifierForVendor?.uuidString ?? "", userID: userID.id)
                let data = await ChatNetworkModel().request(request)
                let result: UpdateNotificationIDRequest.Response? = .configure(data)
                print(result, " ygerfwdas ")
            }
        }
    }
}

