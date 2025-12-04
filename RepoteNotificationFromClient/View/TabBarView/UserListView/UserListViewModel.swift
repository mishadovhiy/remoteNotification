//
//  UserListViewModel.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import Foundation

class UserListViewModel: ObservableObject {
    @Published var userList: [User] = []
    @Published var error: NSError?
    @Published var searchingText: String = ""
    
    func fetchUserList() {
        error = nil
        Task {
            let request = await ChatNetworkModel().request(type: searchingText.isEmpty ? .fetchUsers(.init(id: [])) : .searchUsers(.init(id: [searchingText])))
            let result: [User]? = .configure(request)
            print(result, " tgerfwdsa", searchingText)
            await MainActor.run {
                userList = result ?? []
                print(userList.count, "")
                error = ErrorResponse.configure(request ?? .init())?.error
            }
        }
    }
}
