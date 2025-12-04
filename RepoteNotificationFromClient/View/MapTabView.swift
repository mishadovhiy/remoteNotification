//
//  MapTabView.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 16.10.2025.
//

import SwiftUI

struct MapTabView: View {
    @EnvironmentObject var db: LocalDataBaseManager
    
    var body: some View {
        VStack {
            ScrollView(.vertical) {
                VStack {
                    ForEach(db.db.locations ?? [], id: \.date) { location in
                        Text("\(location.lat): \(location.long)")
                    }
                }
            }
        }
    }
}

#Preview {
    MapTabView()
}
