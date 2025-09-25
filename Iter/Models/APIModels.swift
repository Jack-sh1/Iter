//
//  APIModels.swift
//  Iter
//
//  Created by Assistant on 2025-01-25.
//

import Foundation

// MARK: - API基础响应模型
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let message: String?
    let data: T?
    let error: APIError?
}

struct APIError: Codable, Error {
    let code: String
    let message: String
    let details: [String: String]?
}

// MARK: - 用户认证相关API模型
struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RegisterRequest: Codable {
    let username: String
    let email: String
    let password: String
}

struct AuthResponse: Codable {
    let user: User
    let token: String
    let refreshToken: String
    let expiresAt: Date
}

// MARK: - 行程相关API模型
struct CreateTripRequest: Codable {
    let destination: String
    let departureDate: Date
    let returnDate: Date
    let travelers: Int
    let budget: Double?
    let preferences: [String]?
}

struct UpdateTripRequest: Codable {
    let destination: String?
    let departureDate: Date?
    let returnDate: Date?
    let travelers: Int?
    let budget: Double?
    let preferences: [String]?
}

struct TripListResponse: Codable {
    let trips: [Trip]
    let totalCount: Int
    let page: Int
    let pageSize: Int
}

// MARK: - 任务相关API模型
struct CreateTaskRequest: Codable {
    let tripId: UUID
    let title: String
    let description: String?
    let category: TaskCategory
    let priority: TaskPriority
    let dueDate: Date?
    let estimatedDuration: Int?
}

struct UpdateTaskRequest: Codable {
    let title: String?
    let description: String?
    let category: TaskCategory?
    let priority: TaskPriority?
    let dueDate: Date?
    let estimatedDuration: Int?
    let isCompleted: Bool?
}

// MARK: - 反馈相关API模型
struct FeedbackRequest: Codable {
    let type: String
    let content: String
    let rating: Int?
    let deviceInfo: DeviceInfo?
}

struct DeviceInfo: Codable {
    let platform: String
    let version: String
    let model: String
}

// MARK: - 分页参数
struct PaginationParams: Codable {
    let page: Int
    let pageSize: Int
    let sortBy: String?
    let sortOrder: String? // "asc" or "desc"
}

// MARK: - API端点配置
enum APIEndpoint {
    case login
    case register
    case refreshToken
    case logout
    case userProfile
    case updateProfile
    
    case trips
    case createTrip
    case trip(UUID)
    case updateTrip(UUID)
    case deleteTrip(UUID)
    
    case tasks(UUID) // tripId
    case createTask
    case task(UUID)
    case updateTask(UUID)
    case deleteTask(UUID)
    
    case feedback
    case templates
    
    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .register:
            return "/auth/register"
        case .refreshToken:
            return "/auth/refresh"
        case .logout:
            return "/auth/logout"
        case .userProfile:
            return "/user/profile"
        case .updateProfile:
            return "/user/profile"
            
        case .trips:
            return "/trips"
        case .createTrip:
            return "/trips"
        case .trip(let id):
            return "/trips/\(id)"
        case .updateTrip(let id):
            return "/trips/\(id)"
        case .deleteTrip(let id):
            return "/trips/\(id)"
            
        case .tasks(let tripId):
            return "/trips/\(tripId)/tasks"
        case .createTask:
            return "/tasks"
        case .task(let id):
            return "/tasks/\(id)"
        case .updateTask(let id):
            return "/tasks/\(id)"
        case .deleteTask(let id):
            return "/tasks/\(id)"
            
        case .feedback:
            return "/feedback"
        case .templates:
            return "/templates"
        }
    }
}