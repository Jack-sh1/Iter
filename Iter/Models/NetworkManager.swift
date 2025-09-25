//
//  NetworkManager.swift
//  Iter
//
//  Created by Assistant on 2025-01-25.
//

import Foundation
import Combine

// MARK: - 网络管理器
@MainActor
class NetworkManager: ObservableObject {
    static let shared = NetworkManager()
    
    private let baseURL = "https://api.iter-app.com/v1" // 替换为实际的API地址
    private let session = URLSession.shared
    private var cancellables = Set<AnyCancellable>()
    
    // 认证token
    @Published var authToken: String? {
        didSet {
            if let token = authToken {
                UserDefaults.standard.set(token, forKey: "auth_token")
            } else {
                UserDefaults.standard.removeObject(forKey: "auth_token")
            }
        }
    }
    
    private init() {
        // 从本地存储加载token
        authToken = UserDefaults.standard.string(forKey: "auth_token")
    }
    
    // MARK: - 通用请求方法
    func request<T: Codable>(
        endpoint: APIEndpoint,
        method: HTTPMethod = .GET,
        body: Codable? = nil,
        responseType: T.Type
    ) async throws -> T {
        
        let url = URL(string: baseURL + endpoint.path)!
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // 设置请求头
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // 设置请求体
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                throw NetworkError.encodingError(error)
            }
        }
        
        // 发送请求
        do {
            let (data, response) = try await session.data(for: request)
            
            // 检查HTTP状态码
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            guard 200...299 ~= httpResponse.statusCode else {
                throw NetworkError.httpError(httpResponse.statusCode)
            }
            
            // 解析响应
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                return try decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError(error)
            }
            
        } catch {
            if error is NetworkError {
                throw error
            } else {
                throw NetworkError.networkError(error)
            }
        }
    }
    
    // MARK: - 用户认证API
    func login(email: String, password: String) async throws -> AuthResponse {
        let request = LoginRequest(email: email, password: password)
        let response: APIResponse<AuthResponse> = try await self.request(
            endpoint: .login,
            method: .POST,
            body: request,
            responseType: APIResponse<AuthResponse>.self
        )
        
        if let authData = response.data {
            self.authToken = authData.token
            return authData
        } else {
            throw NetworkError.apiError(response.error?.message ?? "登录失败")
        }
    }
    
    func register(username: String, email: String, password: String) async throws -> AuthResponse {
        let request = RegisterRequest(username: username, email: email, password: password)
        let response: APIResponse<AuthResponse> = try await self.request(
            endpoint: .register,
            method: .POST,
            body: request,
            responseType: APIResponse<AuthResponse>.self
        )
        
        if let authData = response.data {
            self.authToken = authData.token
            return authData
        } else {
            throw NetworkError.apiError(response.error?.message ?? "注册失败")
        }
    }
    
    func logout() async throws {
        let _: APIResponse<String> = try await request(
            endpoint: .logout,
            method: .POST,
            responseType: APIResponse<String>.self
        )
        self.authToken = nil
    }
    
    // MARK: - 行程管理API
    func fetchTrips(page: Int = 1, pageSize: Int = 20) async throws -> TripListResponse {
        let params = PaginationParams(page: page, pageSize: pageSize, sortBy: "departureDate", sortOrder: "desc")
        let response: APIResponse<TripListResponse> = try await request(
            endpoint: .trips,
            method: .GET,
            responseType: APIResponse<TripListResponse>.self
        )
        
        if let tripData = response.data {
            return tripData
        } else {
            throw NetworkError.apiError(response.error?.message ?? "获取行程失败")
        }
    }
    
    func createTrip(_ tripRequest: CreateTripRequest) async throws -> Trip {
        let response: APIResponse<Trip> = try await request(
            endpoint: .createTrip,
            method: .POST,
            body: tripRequest,
            responseType: APIResponse<Trip>.self
        )
        
        if let trip = response.data {
            return trip
        } else {
            throw NetworkError.apiError(response.error?.message ?? "创建行程失败")
        }
    }
    
    func updateTrip(id: UUID, request: UpdateTripRequest) async throws -> Trip {
        let response: APIResponse<Trip> = try await self.request(
            endpoint: .updateTrip(id),
            method: .PUT,
            body: request,
            responseType: APIResponse<Trip>.self
        )
        
        if let trip = response.data {
            return trip
        } else {
            throw NetworkError.apiError(response.error?.message ?? "更新行程失败")
        }
    }
    
    func deleteTrip(id: UUID) async throws {
        let _: APIResponse<String> = try await request(
            endpoint: .deleteTrip(id),
            method: .DELETE,
            responseType: APIResponse<String>.self
        )
    }
    
    // MARK: - 任务管理API
    func fetchTasks(tripId: UUID) async throws -> [Task] {
        let response: APIResponse<[Task]> = try await request(
            endpoint: .tasks(tripId),
            method: .GET,
            responseType: APIResponse<[Task]>.self
        )
        
        if let tasks = response.data {
            return tasks
        } else {
            throw NetworkError.apiError(response.error?.message ?? "获取任务失败")
        }
    }
    
    func createTask(_ taskRequest: CreateTaskRequest) async throws -> Task {
        let response: APIResponse<Task> = try await request(
            endpoint: .createTask,
            method: .POST,
            body: taskRequest,
            responseType: APIResponse<Task>.self
        )
        
        if let task = response.data {
            return task
        } else {
            throw NetworkError.apiError(response.error?.message ?? "创建任务失败")
        }
    }
    
    // MARK: - 反馈API
    func submitFeedback(_ feedback: FeedbackRequest) async throws {
        let _: APIResponse<String> = try await request(
            endpoint: .feedback,
            method: .POST,
            body: feedback,
            responseType: APIResponse<String>.self
        )
    }
    
    // MARK: - 模板API
    func fetchTemplates() async throws -> [TripTemplate] {
        let response: APIResponse<[TripTemplate]> = try await request(
            endpoint: .templates,
            method: .GET,
            responseType: APIResponse<[TripTemplate]>.self
        )
        
        if let templates = response.data {
            return templates
        } else {
            throw NetworkError.apiError(response.error?.message ?? "获取模板失败")
        }
    }
}

// MARK: - HTTP方法枚举
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
    case PATCH = "PATCH"
}

// MARK: - 网络错误类型
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case encodingError(Error)
    case decodingError(Error)
    case networkError(Error)
    case apiError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .invalidResponse:
            return "无效的响应"
        case .httpError(let code):
            return "HTTP错误: \(code)"
        case .encodingError(let error):
            return "编码错误: \(error.localizedDescription)"
        case .decodingError(let error):
            return "解码错误: \(error.localizedDescription)"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .apiError(let message):
            return message
        }
    }
}