//
//  MessageListView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import SwiftUI

struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct MessageListView: View {
    typealias ListData = FetchRecepientsRequest.ResponseData

    @EnvironmentObject var db: LocalDataBaseManager
    
    @State var isLoading: Bool = false
    @State var response: [ListData] = []
    @State var error: NSError?
    
    var needFetch: Bool {
        response.last?.page?.needFetch ?? true
    }
    
    var list: [ListData.ResponseItem] {
        response.flatMap({$0.messages})
    }
    @State var selectedID: String = ""
    
    @ViewBuilder
    var recepientList: some View {
        VStack {
            if let error {
                Text(error.domain)
                Button("reload") {
                    self.error = nil
                    fetchRecepients()
                }
            }
            List(list, id: \.string) { row in

                Button {
                    self.selectedID = row.lastMessage.recipientUserID == db.db.user?.id ? row.lastMessage.authorUserID : row.lastMessage.recipientUserID
                } label: {
                    VStack(alignment: .leading) {
                        Text(row.lastMessage.recipientUserID != db.db.user?.id ? row.lastMessage.recipientUserID : row.lastMessage.authorUserID)
                        Text(row.lastMessage.text.prefix(100))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

            }
            .refreshable {
                self.fetchRecepients()
            }
            if list.isEmpty {
                Text("no data")
                    .onAppear {
                        fetchRecepients()
                    }
            }
        }
    }
    
    var compactBody: some View {
        recepientList
        .overlay {
            VStack {
                NavigationLink("", destination: MessageView(id: selectedID), isActive: .init(get: {
                    !selectedID.isEmpty
                }, set: {
                    if !$0 {
                        selectedID.removeAll()
                    }
                }))
            }
            .hidden()
        }
    }
    @available(iOS 16.0, *)
    @ViewBuilder
    var detailedBody: some View {
//        if #available(iOS 16.0, *) {
            NavigationSplitView() {
                recepientList
            } detail: {
                if !selectedID.isEmpty {
                    
                    MessageView(id: selectedID)
                } else {
                    Text("no data")
                }
                
            }
            .navigationSplitViewStyle(.balanced)

    }
    
    @State var viewSize: CGSize = .zero
    var body: some View {
        let list = list
        
        VStack(content: {
            if viewSize.width <= 420 {
                compactBody
            } else {
                if #available(iOS 16.0, *) {
                    detailedBody
                } else {
                    compactBody
                }
            }
            
        })

        .modifier(ViewSizeReaderModifier(viewSize: $viewSize))
        .overlay {
            if isLoading {
                ProgressView().progressViewStyle(.circular)
            }
        }
        .onChange(of: db.newMessageReceived?.isEmpty) { newValue in
            if let newValue = db.newMessageReceived {
                fetchRecepients()
                if selectedID.isEmpty {
                    db.newMessageReceived = nil

                }
            }
        }
    }
        
    func fetchRecepients() {
        guard let id = db.db.user?.id else {
            return
        }
        isLoading = true
        Task(priority: .background) {
            let request = await ChatNetworkModel().request(type: .fetchRecepients(.init(userID: id)))
            if let resonse = FetchRecepientsRequest.Response.configure(request) {
                print(resonse.messages.count, " tefrwdsaxz ")

                await MainActor.run {
                    self.isLoading = false
                    self.response = [resonse]
                }
            } else {
                await MainActor.run {
                    self.isLoading = false
                    self.error = ErrorResponse.configure(request)?.error ?? .init(domain: "empty response", code: -2)
                }
            }
            
        }
    }
}

#Preview {
    MessageListView()
}
