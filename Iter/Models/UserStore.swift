//
//  UserStore.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation
import SwiftUI

// MARK: - 用户模型
struct User: Identifiable, Codable {
    var id = UUID()
    var username: String
    var email: String
    var avatar: String?
    var createdAt: Date
    var lastLoginAt: Date?
    
    init(username: String, email: String, avatar: String? = nil) {
        self.id = UUID()
        self.username = username
        self.email = email
        self.avatar = avatar
        self.createdAt = Date()
        self.lastLoginAt = nil
    }
}

// MARK: - 用户认证状态管理
@MainActor
class UserStore: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    static let shared = UserStore()
    
    private let userDefaultsKey = "current_user"
    
    private init() {
        loadUserFromStorage()
    }
    
    // MARK: - 用户注册
    func register(username: String, email: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // 模拟网络请求延迟
        try? await _Concurrency.Task.sleep(nanoseconds: 1_500_000_000)
        
        // 验证输入
        guard !username.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "请填写完整信息"
            isLoading = false
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "请输入有效的邮箱地址"
            isLoading = false
            return false
        }
        
        guard password.count >= 6 else {
            errorMessage = "密码长度至少6位"
            isLoading = false
            return false
        }
        
        // 检查用户名是否已存在（模拟）
        if username.lowercased() == "admin" {
            errorMessage = "用户名已存在"
            isLoading = false
            return false
        }
        
        // 创建新用户
        let newUser = User(username: username, email: email)
        currentUser = newUser
        isLoggedIn = true
        
        // 保存到本地存储
        saveUserToStorage()
        
        isLoading = false
        return true
    }
    
    // MARK: - 用户登录
    func login(email: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // 模拟网络请求延迟
        try? await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000)
        
        // 验证输入
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "请填写完整信息"
            isLoading = false
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "请输入有效的邮箱地址"
            isLoading = false
            return false
        }
        
        // 模拟登录验证
        if email == "test@example.com" && password == "123456" {
            let user = User(username: "测试用户", email: email)
            currentUser = user
            isLoggedIn = true
            
            // 更新最后登录时间
            currentUser?.lastLoginAt = Date()
            
            // 保存到本地存储
            saveUserToStorage()
            
            isLoading = false
            return true
        } else {
            errorMessage = "邮箱或密码错误"
            isLoading = false
            return false
        }
    }
    
    // MARK: - 用户登出
    func logout() {
        currentUser = nil
        isLoggedIn = false
        errorMessage = nil
        
        // 清除本地存储
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }
    
    // MARK: - 更新用户信息
    func updateUser(username: String? = nil, email: String? = nil, avatar: String? = nil) {
        guard var user = currentUser else { return }
        
        if let username = username {
            user.username = username
        }
        
        if let email = email {
            user.email = email
        }
        
        if let avatar = avatar {
            user.avatar = avatar
        }
        
        currentUser = user
        saveUserToStorage()
    }
    
    // MARK: - 私有方法
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func saveUserToStorage() {
        guard let user = currentUser else { return }
        
        do {
            let userData = try JSONEncoder().encode(user)
            UserDefaults.standard.set(userData, forKey: userDefaultsKey)
        } catch {
            print("保存用户信息失败: \(error.localizedDescription)")
        }
    }
    
    private func loadUserFromStorage() {
        guard let userData = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            return
        }
        
        do {
            let user = try JSONDecoder().decode(User.self, from: userData)
            currentUser = user
            isLoggedIn = true
        } catch {
            print("加载用户信息失败: \(error.localizedDescription)")
            // 清除损坏的数据
            UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        }
    }
    
    // MARK: - 清除错误信息
    func clearError() {
        errorMessage = nil
    }
}