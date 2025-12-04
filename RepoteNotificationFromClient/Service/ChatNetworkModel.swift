//
//  NetworkModel.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 12.10.2025.
//

import Foundation

struct ChatNetworkModel {
    enum RequestType {
        case fetchMessage(FetchMessageListRequest)
        case fetchRecepients(FetchRecepientsRequest)
        case fetchUsers(FetchUserRequest)
        case searchUsers(SearchUserRequest)

        case updateNotification(UpdateNotificationIDRequest)
        case logIn(LoginRequest)
        case createUser(CreateUserRequest)
        case updateUser(UpdateUserRequest)
        case sendMessage(SendMessageRequest)
        var request: any Requestable {
            switch self {
            case .fetchMessage(let request):
                 request
            case .fetchRecepients(let request):
                 request
            case .fetchUsers(let request):
                 request
            case .updateNotification(let request):
                 request
            case .logIn(let request):
                 request
            case .createUser(let request):
                 request
            case .updateUser(let request):
                 request
            case .sendMessage(let request):
                 request
            case .searchUsers(let request):
                request
            }
        }
    }
    
    
    func request(type: RequestType) async -> Data? {
        return await performRequest(type.request)
    }
    
    func performRequest<T: Requestable>(_ request: T) async -> Data? {
        if let request = await self.request( request) {
            if let result: T.Response = .configure(request) {
                return request
            } else {
                return ErrorResponse.configure(request)?.decode
            }
        } else {
            return ErrorResponse.init(message: "wrong request").decode
        }
    }
    
    func request<T: Requestable>(_ request: T) async -> Data? {
        let url = "https://mishadovhiy.com/apps/other-apps-db/messager/"
        let path = T.path
        let data: Data?
        if T.type == .get {
            data = await self.get(url: .init(string: url + path + ".php?")!, data: request.isEmpty ? nil : request)
        } else {
            data = await self.post(url: .init(string: url + path + ".php?")!, data: request.isEmpty ? nil : request)
        }
        
        //self.get(request: .init(url: .init(string: url + path + ".php")!))
        if let array = try? JSONSerialization.jsonObject(with: data ?? .init()) as? [[String:Any]] {
            print(array, " gterfwed ", )

        } else if let dict = try? JSONSerialization.jsonObject(with: data ?? .init()) as? [String:Any] {
            print(dict, " gterfwed ", )
        }

        if let _ = try? JSONDecoder().decode(T.Response.self, from: data ?? .init()) {
            return data
        } else {
            return data
            //try? JSONDecoder().decode(ErrorResponse.self, from: data ?? .init()).decode
            
        }
    }
}

fileprivate extension ChatNetworkModel {
    func get(url: URL, data: Codable) async -> Data? {
        do {
            let components = try? data.queryString() ?? ""
            let url = URL(string: url.absoluteString + (components ?? ""))!
            print(url, " request ", components)
            var request: URLRequest = .init(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
            request.httpMethod = "GET"
            let data = try await URLSession.shared.data(for: request)
            print(String.init(data: data.0, encoding: .utf8), " response ")

            return data.0
        } catch {
            return ErrorResponse(message: "Error performing request").decode
        }
    }
    
    func post(url: URL, data: Codable) async -> Data? {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            request.httpBody = try JSONEncoder().encode(data)
            let data = try await URLSession.shared.data(for: request)
            print(String.init(data: data.0, encoding: .utf8), "response")
            return data.0
        } catch {
            return ErrorResponse(message: error.localizedDescription ?? "Error performing request").decode
        }
    }
}

extension URLSession {
    enum RequestType: String {
        case get, post, update
    }
}
