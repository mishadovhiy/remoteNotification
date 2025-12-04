//
//  LoginView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var db: LocalDataBaseManager
    @State var createAccountRequest: CreateUserRequest?
    @State var loginRequest: LoginRequest? = .init()
    @State var repatedPassword: String = ""
    var isLoggingIn: Bool {
        get {
            loginRequest != nil
        }
        set {
            setIsLoggingIn(newValue: newValue)
        }
    }
    
    func setIsLoggingIn(newValue: Bool) {
        if newValue {
            createAccountRequest = nil
            loginRequest = .init()
        } else {
            loginRequest = nil
            createAccountRequest = .init()
        }
    }
    
    var body: some View {
        VStack {
            Text(isLoggingIn ? "login" : "creating account")
                .frame(maxHeight: .infinity)
            if let error {
                Text(error.localizedDescription)
            }
            if isLoggingIn {
                login
            } else {
                createAccount
            }
            buttons
            
        }
        .padding(10)
    }
    
    var buttons: some View {
        VStack {
            Button("continiue") {
                configurePressed()
            }
            Spacer()
            Button(!isLoggingIn ? "already have an account? \nLogin" : "Don't have an account?\nCreate Account") {
                setIsLoggingIn(newValue: !isLoggingIn)
            }
        }
        .frame(maxHeight: .infinity)
    }
    
    
    func toggleViewStatePressed() {
        
    }
    @State var error: NSError?
    func configurePressed() {
        let request: any Requestable
        if isLoggingIn {
            request = self.loginRequest!
        } else {
            if repatedPassword == createAccountRequest?.password {
                request = self.createAccountRequest!

            } else {
                request = CreateUserRequest()
            }
        }
        if request.isEmpty {
            error = ErrorResponse(message: "All field requered").error
            return
        }
        error = nil
        Task {
            let response = await ChatNetworkModel().request(request)
            
            if let login: LoginRequest.Response = .configure(response) {
                await MainActor.run {
                    if login.user != nil {
                        db.db.user = login.user
                        print(db.db.user, " grefwds")
                    } else {
                        error = ErrorResponse.configure(response)?.error ?? .init(domain: "unknown error", code: -1)
                    }
                }
            } else if let createAccount:LoginRequest.Response = .configure(response) {
                if createAccount.user != nil {
                    db.db.user = createAccount.user
                } else {
                    error = ErrorResponse.configure(response)?.error ?? .init(domain: "unknown error", code: -1)
                }
            } else {
                error = ErrorResponse.configure(response)?.error ?? .init(domain: "unknown error", code: -1)
            }
        }
    }
    
    var login: some View {
        HStack {
            tf(text: .init(get: {
                loginRequest?.user.email ?? ""
            }, set: {
                loginRequest?.user.email = $0
            }), label: "username or email")
            .frame(maxWidth: .infinity)
            
            tf(text: .init(get: {
                loginRequest?.password ?? ""
            }, set: {
                loginRequest?.password = $0
            }), label: "password")
            .frame(maxWidth: .infinity)
        }
    }
    
    var createAccount: some View {
        VStack {
            tf(text: .init(get: {
                createAccountRequest?.user.email ?? ""
            }, set: {
                createAccountRequest?.user.email = $0
            }), label: "email")
            tf(text: .init(get: {
                createAccountRequest?.user.name ?? ""
            }, set: {
                createAccountRequest?.user.name = $0
            }), label: "name")
            HStack {
                tf(text: .init(get: {
                    createAccountRequest?.password ?? ""
                }, set: {
                    createAccountRequest?.password = $0
                }), label: "password")
                tf(text: .init(get: {
                    repatedPassword ?? ""
                }, set: {
                    repatedPassword = $0
                }), label: "repeat password")
            }
        }
    }
    
    func tf(text: Binding<String>, label: String) -> some View {
        VStack(alignment: .leading) {
            Text(label)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.leading)
            TextField("", text: text)
                .frame(maxHeight: .infinity)
        }
        .frame(height: 60, alignment: .leading)
        .padding(.horizontal, 10)
        .background(.gray.opacity(0.2))
        .cornerRadius(4)
    }
}

#Preview {
    LoginView()
}
