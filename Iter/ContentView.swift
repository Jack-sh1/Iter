//
//  ContentView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userStore = UserStore.shared
    
    var body: some View {
        Group {
            if userStore.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: userStore.isLoggedIn)
    }
}

#Preview {
    ContentView()
}
