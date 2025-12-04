//
//  MessageView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 13.10.2025.
//

import SwiftUI

struct MessageView: View {
    
    let id: String
    @EnvironmentObject var db: LocalDataBaseManager
    @State var response: [FetchMessageListRequest.Response]?
    @State var recepientUser: User?
    @State var enteringText: String = ""
    @State var scrollToFirst: String? = nil
    @State var isLoading: Bool = false
    @FocusState var isKeyboardActive: Bool
    var messages: [Message] {
        response?.flatMap({$0.messages}).sorted(by: {$0.date < $1.date}) ?? []
    }
    @State var scrollOffset: CGPoint = .zero
    @State var scrollOffsetReaderSize: CGSize = .zero
    @ViewBuilder
    func rowItem(row: Message, allMessages: [Message]) -> some View {
        let currentUser = row.authorUserID == db.db.user?.id
        let index = allMessages.firstIndex(of: row)
        HStack {
            if currentUser {
                Spacer().frame(minWidth: 20)
            }
            VStack(alignment: .trailing) {
                Text(row.text)
                Text(row.createdAt)
                    .multilineTextAlignment(.trailing)
                    .font(.system(size: 8, weight: .medium))
                    .opacity(0.4)
            }
            
            .padding(5)
            .background(.blue.opacity(0.1))
            .cornerRadius(4)
            if !currentUser {
                Spacer().frame(minWidth: 20)
            }
        }
        .frame(maxWidth: .infinity)
        .id(index)
        .onAppear {
            print(index, " gtefrwedaws ")
            if index == 0 {
                fetchMessages()
            }
        }
//        .onAppear {
//            if messages.first == row {
//                print("fetching messages ", self.response?.count)
//                fetchMessages()
//            }
//        }
    }
    @State var lastID: String? = nil
    @ViewBuilder
    var contentScroll: some View {
        let messages = messages
        ScrollViewReader(content: { proxy in
            ScrollView(.vertical) {
                LazyVStack {
                    Spacer().frame(height: 10)
//                    Color.red.modifier(ViewSizeReaderModifier(position: $scrollOffset))
                    ForEach(0..<messages.count, id: \.self) { i in
                        let row = messages[i]
                        rowItem(row: row, allMessages: messages)
                    }
                    Spacer().frame(height: 60)

                }
                .padding(.horizontal, 10)
            }
            .onChange(of: scrollToFirst) { newValue in
                if scrollToFirst?.isEmpty ?? true {
                    return
                }
                if let lastID {
                    self.scrollToFirst = nil
//                    withAnimation {
                        proxy.scrollTo(lastID)
                        self.lastID = nil
//                    }
                } else {
                    self.scrollToFirst = nil
                    withAnimation {
                        proxy.scrollTo(scrollToFirst)
                        self.lastID = nil
                    }
                }
            }
        })
        .modifier(ViewSizeReaderModifier(viewSize: $scrollOffsetReaderSize))
//        .onPreferenceChange(ScrollOffsetKey.self) { newY in
//            if abs(newY - scrollOffset.y) > 1 {
//                scrollOffset.y = newY
//            }
//        }
        .refreshable {
            self.fetchMessages(new: true)
        }
        
    }
    @State var recepientPresenting: Bool = false
    var messageContainerHeight: CGFloat {
        let size = enteringText.textSize(inWindth: viewSize.width - (20 + 35), fontSize: 14).height + 15
        if size < 40 {
            return 40
        } else {
            if size > viewSize.height / 2 {
                return viewSize.height / 2
            } else {
                return size
            }
        }
    }
    var body: some View {
        VStack(spacing: 0, content: {
            if #available(iOS 16.0, *) {
                contentScroll
                    .scrollDismissesKeyboard(.interactively)
            } else {
                contentScroll
            }
            
            
        })
        .overlay(content: {
            VStack {
                Spacer()
                messageTextField
            }
        })
        .navigationTitle("")                // hide default
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .principal) {
                                VStack(content: {
                                    Text(recepientUser?.name ?? id)
                                    Text((recepientUser?.email ?? "") + " \(response?.count ?? 0)/ \(messages.count)")
                                        .font(.footnote)
                                        .opacity(0.5)
                                })
                                    .onTapGesture {
                                        self.recepientPresenting.toggle()
                                    }
                                    .overlay {
                                        if isLoading {
                                            ProgressView().progressViewStyle(.circular)
                                        }
                                    }
                            }
                        }
            .onAppear {
                fetchMessages()
                Task {
                    let data = await ChatNetworkModel().request(type:.fetchUsers(.init(id: [id])))
                    let result: [User]? = .configure(data)
                    await MainActor.run {
                        self.recepientUser = result?.first
                    }
                }
            }
            .onChange(of: db.newMessageReceived?.isEmpty) { newValue in
                if db.newMessageReceived != nil {
                    print(db.newMessageReceived, " tyhrtgrfsda ")
                    let userID = db.newMessageReceived?["userID"]
                    if "\(userID ?? 0)" == self.id {
                        self.fetchMessages(new: true)
                    }
                    self.db.newMessageReceived?.removeAll()
                }
            }
            .sheet(isPresented: $recepientPresenting, content: {
                UserProfileView(userID: self.id)
            })
            .modifier(ViewSizeReaderModifier(viewSize: $viewSize))
    }
    
    var messageTextField: some View {
        HStack(spacing: -5) {
            if #available(iOS 16.0, *) {
                TextEditor(text: $enteringText)
                    .background(Color.clear)
                    .scrollContentBackground(.hidden)
                    .font(.system(size: 14))
                    .focused($isKeyboardActive)
            } else {
                TextEditor(text: $enteringText)
                    .background(Color.clear)
                    .font(.system(size: 14))
                    .focused($isKeyboardActive)
            }
        }
        .onChange(of: isKeyboardActive) { newValue in
            if newValue {
                self.scrollToFirst = "\(self.messages.count - 1)"
            }
        }
        .overlay {
            if enteringText.isEmpty {
                HStack {
                    Text("Message")
                        .opacity(0.2)
                    Spacer()
                }
                .padding(.leading, 5)
                .padding(.top, 0)
            }
        }
        .padding(.trailing, 5)
        .padding(.leading, 10)
        
        .frame(maxHeight: messageContainerHeight)
        .animation(.smooth, value: enteringText)
        .background(.black.opacity(0.9))
        .background(.gray.opacity(0.1))
        .cornerRadius(40)
        .padding(10)
        .overlay {
            HStack {
                Spacer()
                sendButton
            }
            .padding(.trailing, 20)
        }
    }
    
    var sendButton: some View {
        VStack {
            Button("+") {
                sendPressed()
            }
            .frame(width: 45, height: 45)
            .background(.blue.opacity(0.8))
            .cornerRadius(50)
            .tint(.white)
            
            Spacer()
        }
        .padding(.top, -3)
    }
    
    func sendPressed() {
        if enteringText.isEmpty {
            return
        }
        Task {
            let message = SendMessageRequest(authorName: db.db.user?.name ?? "unknown user", message: .init(text: enteringText, authorUserID: self.db.db.user?.id ?? "", recipientUserID: self.id, createdAt: "\(Date())"))
            print(message, "tgerfeaefsf")
            let data = await ChatNetworkModel().request(type:.sendMessage(message))
            if let ok = SendMessageRequest.Response.configure(data) {
                await MainActor.run {
                    self.fetchMessages(new: true)
                    self.enteringText.removeAll()
                }
            }
        }
    }
    var lastResponseOffset: Int {
        response?.first?.total ?? 0
    }
    
    @State var viewSize: CGSize = .zero
    func fetchMessages(new: Bool = false) {
        if isLoading {
            return
        }
        guard let id = db.db.user?.id else {
            return
        }
        let messages = self.messages.count
        let canFetch: Bool
        if new {
            canFetch = true
        } else {
            if response?.last?.total == nil {
                canFetch = true
            } else {
                if response?.last?.total ?? 0 <= (messages + 1) {
                    canFetch = false
                } else {
                    canFetch = true
                }
                print(response?.last?.total ?? 0, " rgefdsax ", messages, " canFetch", canFetch)

            }
            
        }
        if !canFetch {
            print("cannot fetch")
            return
        }

        isLoading = true
        var lastID = self.lastID
        let offset = response?.last == nil ? 0 : messages + 1
        scrollToFirst = ""

        Task(priority: .background) {
            
            let data = await ChatNetworkModel().request(type: .fetchMessage(.init(id: [id, self.id], offset: new ? 0 : (offset))))
            if let response = FetchMessageListRequest.Response.configure(data) {
                let last = self.messages.last
                await MainActor.run {
                    if self.response == nil {
                        self.response = []
                    }
                    if new {
                        self.response = [response]
                    } else {
                        self.response?.append(response)
                    }
                    DispatchQueue.main.async {
                        self.lastID = lastID
                        self.scrollToFirst = "\(self.messages.count - 1)"
                        isLoading = false
                    }
                }
            } else {
                await MainActor.run {
                    isLoading = false
                }
            }
        }
    }
}
