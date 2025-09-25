//
//  ErrorHandler.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation
import SwiftUI

class ErrorHandler: ObservableObject {
    static let shared = ErrorHandler()
    
    @Published var currentError: AppError?
    @Published var isShowingError: Bool = false
    
    private var retryAttempts: [String: Int] = [:]
    private let maxRetryAttempts = 3
    private let retryDelays: [TimeInterval] = [1.0, 2.0, 4.0] // 指数退避
    
    private init() {}
    
    // MARK: - 错误处理
    func handle(_ error: Error, context: String = "", canRetry: Bool = true) {
        let appError = AppError.from(error, context: context, canRetry: canRetry)
        
        DispatchQueue.main.async {
            self.currentError = appError
            self.isShowingError = true
        }
        
        // 记录错误日志
        logError(appError)
    }
    
    func dismissError() {
        DispatchQueue.main.async {
            self.currentError = nil
            self.isShowingError = false
        }
    }
    
    // MARK: - 重试机制
    func retry<T>(
        operation: @escaping () async throws -> T,
        operationId: String,
        maxAttempts: Int = 3
    ) async throws -> T {
        let currentAttempt = retryAttempts[operationId] ?? 0
        
        do {
            let result = try await operation()
            // 成功后重置重试计数
            retryAttempts.removeValue(forKey: operationId)
            return result
        } catch {
            let nextAttempt = currentAttempt + 1
            retryAttempts[operationId] = nextAttempt
            
            if nextAttempt < maxAttempts {
                // 计算延迟时间（指数退避）
                let delayIndex = min(nextAttempt - 1, retryDelays.count - 1)
                let delay = retryDelays[delayIndex]
                
                print("操作失败，\(delay)秒后重试 (第\(nextAttempt)次重试)")
                
                await withCheckedContinuation { continuation in
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        continuation.resume()
                    }
                }
                return try await retry(operation: operation, operationId: operationId, maxAttempts: maxAttempts)
            } else {
                // 达到最大重试次数，抛出错误
                retryAttempts.removeValue(forKey: operationId)
                throw error
            }
        }
    }
    
    // MARK: - 网络错误特殊处理
    func handleNetworkError(_ error: NetworkError, operation: @escaping () async throws -> Void) async {
        switch error {
        case .networkError:
            // 网络连接错误，等待网络恢复
            await waitForNetworkRecovery()
            try? await operation()
            
        case .httpError(let code):
            if code == 408 { // 超时错误
                do {
                    try await retry(operation: operation, operationId: "timeout_retry")
                } catch {
                    handle(error, context: "网络超时重试失败")
                }
            } else if code >= 500 {
                // 服务器错误，可以重试
                do {
                    try await retry(operation: operation, operationId: "server_error_retry")
                } catch {
                    handle(error, context: "服务器错误重试失败")
                }
            } else {
                // 客户端错误，不重试
                handle(error, context: "客户端错误", canRetry: false)
            }
            
        default:
            handle(error, context: "网络错误")
        }
    }
    
    private func waitForNetworkRecovery() async {
        while !DataSyncManager.shared.isOnline {
            await withCheckedContinuation { continuation in
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    continuation.resume()
                }
            }
        }
    }
    
    // MARK: - 错误日志
    private func logError(_ error: AppError) {
        let timestamp = DateFormatter.iso8601.string(from: Date())
        let logEntry = "[\(timestamp)] \(error.title): \(error.message)"
        
        print("🚨 Error: \(logEntry)")
        
        // 可以在这里添加更复杂的日志记录逻辑
        // 比如写入文件、发送到分析服务等
    }
}

// MARK: - 应用错误模型
struct AppError: Identifiable, LocalizedError {
    let id = UUID()
    let title: String
    let message: String
    let canRetry: Bool
    let underlyingError: Error?
    
    var errorDescription: String? {
        return message
    }
    
    static func from(_ error: Error, context: String = "", canRetry: Bool = true) -> AppError {
        if let networkError = error as? NetworkError {
            return AppError(
                title: "网络错误",
                message: networkError.localizedDescription,
                canRetry: canRetry,
                underlyingError: error
            )
        } else if let urlError = error as? URLError {
            return AppError(
                title: "连接错误",
                message: urlError.localizedDescription,
                canRetry: canRetry,
                underlyingError: error
            )
        } else {
            return AppError(
                title: "操作失败",
                message: context.isEmpty ? error.localizedDescription : "\(context): \(error.localizedDescription)",
                canRetry: canRetry,
                underlyingError: error
            )
        }
    }
}

// MARK: - 错误显示视图
struct AppErrorView: View {
    let error: AppError
    let onRetry: (() -> Void)?
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            
            Text(error.title)
                .font(.headline)
                .multilineTextAlignment(.center)
            
            Text(error.message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Button("确定") {
                    onDismiss()
                }
                .buttonStyle(.bordered)
                
                if error.canRetry, let onRetry = onRetry {
                    Button("重试") {
                        onRetry()
                        onDismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 8)
        .padding(.horizontal, 32)
    }
}

// MARK: - 扩展 DateFormatter
extension DateFormatter {
    static let iso8601: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        return formatter
    }()
}