//
//  IterApp.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

@main
struct IterApp: App {
    @StateObject private var themeManager = ThemeManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
    }
}
