//
//  UserListView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import SwiftUI

struct UserListView: View {
    
    @EnvironmentObject var db: LocalDataBaseManager
    @StateObject var viewModel: UserListViewModel = .init()
    var body: some View {
        VStack(content: {
            TextField("search", text: $viewModel.searchingText)
            if let error = viewModel.error?.localizedDescription {
                Text(error)
                    .foregroundColor(.red)
            }
            Button {
                detailPresenting.toggle()
            } label: {
                Text("Menu")
            }

            List(viewModel.userList, id: \.id, rowContent: { user in
                NavigationLink {
                    MessageView(id: user.id)
                } label: {
                    VStack(alignment: .leading) {
                        HStack {
                            Text(user.name)
                                .multilineTextAlignment(.leading)

                            Spacer()
                            Text(user.id)
                                .multilineTextAlignment(.trailing)

                        }
                        Text(user.email)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity)
                }

                Divider()
            })
        })
        .onChange(of: viewModel.searchingText) { newValue in
            viewModel.fetchUserList()
        }
        .refreshable {
            viewModel.fetchUserList()
        }
        .onAppear {
            viewModel.fetchUserList()
        }
        .sheet(isPresented: $detailPresenting) {
            if #available(iOS 16.0, *) {
                menuView
                    .presentationDetents([.medium])
            } else {
                menuView
            }
        }
    }
    @State var detailPresenting: Bool = false
    
    var menuView: some View {
        VStack {
            Button {
                db.db.user = nil
            } label: {
                Text("logout")
                    .foregroundColor(.red)
            }
            

        }
    }
    
}

#Preview {
    UserListView()
}
