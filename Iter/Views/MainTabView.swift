//
//  MainTabView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var tripStore = TripStore()
    @State private var selectedTab = 0
    @State private var showCreateTrip = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 行程页面
            HomeView(tripStore: tripStore)
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "suitcase.fill" : "suitcase")
                    Text("行程")
                }
                .tag(0)
            
            // 创建页面（占位，实际通过sheet弹出）
            Color.clear
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                    Text("创建")
                }
                .tag(1)
            
            // 我的页面
            ProfileView(tripStore: tripStore)
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "person.fill" : "person")
                    Text("我的")
                }
                .tag(2)
        }
        .accentColor(.blue)
        .onChange(of: selectedTab) { newValue in
            // 当点击创建标签时，弹出创建页面并重置选中状态
            if newValue == 1 {
                showCreateTrip = true
                // 延迟重置选中状态，避免视觉闪烁
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    selectedTab = 0
                }
            }
        }
        .sheet(isPresented: $showCreateTrip) {
            CreateTripView(tripStore: tripStore)
        }
    }
}

#Preview {
    MainTabView()
}