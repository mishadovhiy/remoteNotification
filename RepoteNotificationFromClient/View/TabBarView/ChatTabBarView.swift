//
//  TabBarView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import SwiftUI

struct ChatTabBarView: View {
    
    @EnvironmentObject var db: LocalDataBaseManager
    @State var selectedTab: TabBarTab = .messageList
    
    enum TabBarTab: String, CaseIterable {
        case messageList
        case userList
    }
    
    var body: some View {
        NavigationView {
            VStack(content: {
                HStack {
                    switch selectedTab {
                    case .messageList:
                        MessageListView()
                    case .userList:
                        UserListView()
                    }
                }
                .animation(.bouncy, value: selectedTab)
                tabBarButtons
            })
        }
        
        .onAppear {
            AppDelegate.didReciveNotification = {
                self.db.newMessageReceived = $0
            }
            fetchProfile()
        }
    }
    
    var tabBarButtons: some View {
        HStack {
            ForEach(TabBarTab.allCases, id: \.rawValue) { tab in
                Button(tab.rawValue) {
                    self.selectedTab = tab
                }
                Divider()
            }
        }
        .frame(height: 35)
    }
    
    @ViewBuilder
    var userDetailView: some View {
        let userData = db.db.user?.dictionary ?? [:]
        VStack {
            ForEach(Array(userData.keys).sorted(by: {$0 >= $1}), id: \.self) { key in
                HStack(alignment: .firstTextBaseline) {
                    Text(key + ": ")
                        .font(.system(size: 12))
                        .opacity(0.5)

                    Spacer()
                    Text(userData[key] as? String ?? "")
                        .font(.system(size: 14))
                        .opacity(0.8)
                        .multilineTextAlignment(.trailing)
                }
                Divider()
            }
            
        }
        .padding(.horizontal, 10)
    }
    
    func fetchProfile() {
        guard let id = db.db.user?.id else {
            return
        }
        Task {
            let request = await ChatNetworkModel().request(type: .fetchUsers(.init(id: [id])))
            let result: [User]? = .configure(request)
            let user = result?.first(where: {
                $0.id == id
            })
            await MainActor.run {
                print(user, " userdata ")
                db.db.user = user
            }
        }
    }
}

#Preview {
    ChatTabBarView()
}
