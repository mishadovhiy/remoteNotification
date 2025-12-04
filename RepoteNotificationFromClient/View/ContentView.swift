//
//  ContentView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 01.09.2025.
//

import SwiftUI

struct ContentView: View {
    @State var oponentToken: String = ""
    @EnvironmentObject var db: LocalDataBaseManager
    var body: some View {
        VStack {
            if db.db.user == nil {
                LoginView()
            } else {
                ChatTabBarView()
            }
        }
    }
}

#Preview {
    ContentView()
}

extension UINavigationController {
    override open func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        topViewController?.hidesBottomBarWhenPushed = true
    }
}
