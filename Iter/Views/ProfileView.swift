//
//  ProfileView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var userStore = UserStore.shared
    @State private var showLoginView = false
    @State private var showRegisterView = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景渐变
                LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.05), Color.themeBackground]),
                startPoint: .top,
                endPoint: .bottom
            )
                .ignoresSafeArea()
                
                if userStore.isLoggedIn {
                    LoggedInProfileView()
                } else {
                    NotLoggedInProfileView(
                        onLogin: {
                            showLoginView = true
                        },
                        onRegister: {
                            showRegisterView = true
                        }
                    )
                }
            }
            .navigationTitle("个人中心")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showLoginView) {
            LoginView()
        }
        .sheet(isPresented: $showRegisterView) {
            RegisterView()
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

// 未登录状态的视图
struct NotLoggedInProfileView: View {
    let onLogin: () -> Void
    let onRegister: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            // 头部图标和标题
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.blue.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "person.circle")
                        .font(.system(size: 50, weight: .light))
                        .foregroundColor(.blue)
                }
                
                VStack(spacing: 8) {
                    Text("欢迎使用 Iter")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("登录后享受完整的旅行规划体验")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.top, 40)
            
            // 登录和注册按钮
            VStack(spacing: 16) {
                Button(action: onLogin) {
                    Text("登录")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                }
                
                Button(action: onRegister) {
                    Text("注册新账户")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
}

// 已登录状态的视图
struct LoggedInProfileView: View {
    @StateObject private var userStore = UserStore.shared
    @State private var showUserProfileEdit = false
    @State private var showSettings = false
    @State private var showHelpFeedback = false
    
    var body: some View {
        VStack(spacing: 24) {
            // 用户信息头部
            VStack(spacing: 16) {
                // 头像
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    if let user = userStore.currentUser {
                        Text(String(user.username.prefix(1)).uppercased())
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(.blue)
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(.blue)
                    }
                }
                
                // 用户名和邮箱
                VStack(spacing: 4) {
                    if let user = userStore.currentUser {
                        Text(user.username)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(user.email)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.top, 20)
            
            // 功能菜单
            VStack(spacing: 0) {
                ProfileMenuRow(
                    icon: "person.crop.circle",
                    title: "个人信息",
                    subtitle: "编辑个人资料"
                ) {
                    showUserProfileEdit = true
                }
                
                Divider()
                    .padding(.leading, 76)
                
                ProfileMenuRow(
                    icon: "gear",
                    title: "设置",
                    subtitle: "应用偏好设置"
                ) {
                    showSettings = true
                }
                
                Divider()
                    .padding(.leading, 76)
                
                ProfileMenuRow(
                    icon: "questionmark.circle",
                    title: "帮助与反馈",
                    subtitle: "获取帮助或提供反馈"
                ) {
                    showHelpFeedback = true
                }
                
                Divider()
                    .padding(.leading, 76)
                
                ProfileMenuRow(
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "退出登录",
                    subtitle: "安全退出当前账户"
                ) {
                    userStore.logout()
                }
            }
            .background(Color.themeBackground)
            .cornerRadius(12)
            .padding(.horizontal, 16)
            
            Spacer()
        }
        .sheet(isPresented: $showUserProfileEdit) {
            UserProfileEditView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showHelpFeedback) {
            HelpFeedbackView()
        }
    }
}

struct ProfileHeaderView: View {
    var body: some View {
        VStack(spacing: 20) {
            // Profile header content
            Text("个人信息")
                .font(.title2)
                .fontWeight(.semibold)
        }
        .padding()
    }
}

struct ProfileContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            // Profile content
            Text("个人设置")
                .font(.headline)
        }
        .padding()
    }
}