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
        
        do {
            // 调用真实API
            let authResponse = try await NetworkManager.shared.register(
                username: username,
                email: email,
                password: password
            )
            
            // 更新用户状态
            currentUser = authResponse.user
            isLoggedIn = true
            
            // 保存到本地存储
            saveUserToStorage()
            
            isLoading = false
            return true
            
        } catch {
            // 处理API错误
            if let networkError = error as? NetworkError {
                errorMessage = networkError.localizedDescription
            } else {
                errorMessage = "注册失败，请稍后重试"
            }
            isLoading = false
            return false
        }
    }
    
    // MARK: - 用户登录
    func login(email: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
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
        
        do {
            // 调用真实API
            let authResponse = try await NetworkManager.shared.login(
                email: email,
                password: password
            )
            
            // 更新用户状态
            currentUser = authResponse.user
            isLoggedIn = true
            
            // 保存到本地存储
            saveUserToStorage()
            
            isLoading = false
            return true
            
        } catch {
            // 处理API错误
            if let networkError = error as? NetworkError {
                errorMessage = networkError.localizedDescription
            } else {
                errorMessage = "登录失败，请稍后重试"
            }
            isLoading = false
            return false
        }
    }
    
    // MARK: - 用户登出
    func logout() async {
        isLoading = true
        
        do {
            // 调用API登出
            try await NetworkManager.shared.logout()
        } catch {
            // 即使API调用失败，也要清除本地状态
            print("登出API调用失败: \(error.localizedDescription)")
        }
        
        // 清除本地状态
        currentUser = nil
        isLoggedIn = false
        errorMessage = nil
        
        // 清除本地存储
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        
        isLoading = false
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