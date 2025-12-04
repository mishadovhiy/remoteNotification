//
//  LocalDBManager.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import Foundation
import Combine

class LocalDataBaseManager:ObservableObject {
    private let dbkey = "db8"
    @Published var deviceSize:CGSize = .zero
    static let adviceLimit:Int = 4
    @Published var message: [String] = []
    @Published var db:DataBase = .init() {
        didSet {
            if dataLoaded {
                if Thread.isMainThread {
                    DispatchQueue(label: "db", qos: .userInitiated).async {
                        UserDefaults.standard.set(self.db.decode ?? .init(), forKey: self.dbkey)
                    }
                } else {
                    UserDefaults.standard.set(self.db.decode ?? .init(), forKey: dbkey)
                }
            } else {
                dataLoaded = true
            }
        }
    }
    
    init() {
        self.fetch()
    }



    private var dataLoaded = false
    func fetch() {
        if Thread.isMainThread {
            DispatchQueue(label: "db", qos: .userInitiated).async {
                self.performFetchDB()
            }
        }
        else {
            self.performFetchDB()
            
        }
    }

    @Published var adPresenting:Bool = false
    @Published var adPresentingValue:Set<AnyCancellable> = []

    @Published var navHeight:CGFloat = .zero
    @Published var navHeightValue:Set<AnyCancellable> = []
    @Published var newMessageReceived:  [AnyHashable : Any]? = nil
    private func performFetchDB() {
        let db = UserDefaults.standard.data(forKey: dbkey)
        DispatchQueue.main.async {
            self.dataLoaded = false
            self.db = .configure(db) ?? .init()
        }
    }
}
