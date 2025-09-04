//
//  ProfileView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var tripStore: TripStore
    
    private var backgroundGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [Color(.systemBackground), Color.blue.opacity(0.02)]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    private var completedTripsCount: Int {
        tripStore.trips.filter { $0.isCompleted }.count
    }
    
    private var totalTasksCount: Int {
        tripStore.trips.flatMap { $0.tasks }.count
    }
    
    var body: some View {
        
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 用户信息区域
                    VStack(spacing: 16) {
                        // 头像
                        ZStack {
                            let avatarGradient = LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.05)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            Circle()
                                .fill(avatarGradient)
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "person.fill")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(.blue)
                        }
                        
                        VStack(spacing: 6) {
                            Text("旅行者")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            Text("探索世界，记录美好")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        // 统计信息
                        HStack(spacing: 24) {
                            VStack(spacing: 4) {
                                Text("\(tripStore.trips.count)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                Text("行程")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            VStack(spacing: 4) {
                                Text("\(completedTripsCount)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                Text("已完成")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
// 模拟网络请求延迟
                            VStack(spacing: 4) {
                                Text("\(totalTasksCount)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                                Text("任务")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(24)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    // 功能菜单
                    VStack(spacing: 0) {
                        ProfileMenuRow(
                            icon: "gear",
                            title: "设置",
                            subtitle: "通知、隐私等",
                            action: {}
                        )
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "questionmark.circle",
                            title: "帮助与反馈",
                            subtitle: "使用指南、意见建议",
                            action: {}
                        )
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "info.circle",
                            title: "关于我们",
                            subtitle: "版本信息、开发团队",
                            action: {}
                        )
                        
                        Divider()
                            .padding(.leading, 60)
                        
                        ProfileMenuRow(
                            icon: "star",
                            title: "评价应用",
                            subtitle: "在App Store中评价",
                            action: {}
                        )
                    }
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    // 版本信息
                    VStack(spacing: 8) {
                        Text("Iter 旅行助手")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                        
                        Text("版本 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 16)
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
            .background(backgroundGradient)
        }
    }
}

struct ProfileMenuRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProfileView(tripStore: TripStore())
}