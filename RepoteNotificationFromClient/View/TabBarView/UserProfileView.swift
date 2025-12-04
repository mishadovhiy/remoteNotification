//
//  UserProfileView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import SwiftUI

struct UserProfileView: View {
    let userID: String
    @EnvironmentObject var db: LocalDataBaseManager
    @State var user: User?
    
    var body: some View {
        if #available(iOS 16.0, *) {
            bodyContent
                .presentationDetents([.medium])
        } else {
            bodyContent
        }
    }
    
    @ViewBuilder
    var bodyContent: some View {
        let dictionary = user?.dictionary ?? [:]
        VStack(content: {
            ForEach(Array(dictionary.keys), id: \.self) { key in
                HStack {
                    Text(key)
                    Spacer()
                    Text(dictionary[key] as? String ?? "")
                }
            }
        })
            .onAppear {
                Task {
                    let data = await ChatNetworkModel().request(type: .fetchUsers(.init(id: [userID])))
                    let response: FetchUserRequest.Response? = .configure(data)
                    await MainActor.run {
                        self.user = response?.first
                    }
                }
            }
    }
}

