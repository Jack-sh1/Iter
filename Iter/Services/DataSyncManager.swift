//
//  DataSyncManager.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation
import Network
import SwiftUI

class DataSyncManager: ObservableObject {
    static let shared = DataSyncManager()
    
    @Published var isOnline: Bool = true
    @Published var isSyncing: Bool = false
    @Published var lastSyncDate: Date?
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private var pendingOperations: [PendingOperation] = []
    
    private init() {
        startNetworkMonitoring()
        loadPendingOperations()
    }
    
    // MARK: - Network Monitoring
    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            let wasOnline = self?.isOnline ?? false
            DispatchQueue.main.async {
                self?.isOnline = path.status == .satisfied
                
                // Execute pending operations when network is restored
                if !wasOnline && self?.isOnline == true {
                    _Concurrency.Task {
                        await self?.syncPendingOperations()
                    }
                }
            }
        }
        monitor.start(queue: queue)
    }
    
    // MARK: - 离线操作管理
    func addPendingOperation(_ operation: PendingOperation) {
        pendingOperations.append(operation)
        savePendingOperations()
    }
    
    private func savePendingOperations() {
        if let encoded = try? JSONEncoder().encode(pendingOperations) {
            UserDefaults.standard.set(encoded, forKey: "PendingOperations")
        }
    }
    
    private func loadPendingOperations() {
        if let data = UserDefaults.standard.data(forKey: "PendingOperations"),
           let decoded = try? JSONDecoder().decode([PendingOperation].self, from: data) {
            pendingOperations = decoded
        }
    }
    
    // MARK: - 数据同步
    func syncPendingOperations() async {
        guard isOnline && !isSyncing else { return }
        
        await MainActor.run {
            isSyncing = true
        }
        
        var completedOperations: [PendingOperation] = []
        
        for operation in pendingOperations {
            do {
                switch operation.type {
                case .createTrip:
                    if let data = operation.data,
                       let request = try? JSONDecoder().decode(CreateTripRequest.self, from: data) {
                        _ = try await NetworkManager.shared.createTrip(request)
                        completedOperations.append(operation)
                    }
                    
                case .updateTrip:
                    if let data = operation.data,
                       let request = try? JSONDecoder().decode(UpdateTripRequest.self, from: data) {
                        _ = try await NetworkManager.shared.updateTrip(id: UUID(uuidString: operation.entityId)!, request: request)
                        completedOperations.append(operation)
                    }
                    
                case .deleteTrip:
                    try await NetworkManager.shared.deleteTrip(id: UUID(uuidString: operation.entityId)!)
                    completedOperations.append(operation)
                    
                case .submitFeedback:
                    if let data = operation.data,
                       let request = try? JSONDecoder().decode(FeedbackRequest.self, from: data) {
                        try await NetworkManager.shared.submitFeedback(request)
                        completedOperations.append(operation)
                    }
                }
            } catch {
                print("同步操作失败: \(error)")
                // 如果是网络错误，保留操作以便稍后重试
                if error is NetworkError {
                    continue
                } else {
                    // 如果是其他错误，移除操作
                    completedOperations.append(operation)
                }
            }
        }
        
        // 移除已完成的操作
        pendingOperations.removeAll { operation in
            completedOperations.contains { $0.id == operation.id }
        }
        savePendingOperations()
        
        await MainActor.run {
            isSyncing = false
            lastSyncDate = Date()
        }
    }
    
    // MARK: - 强制同步
    func forcSync() async {
        await syncPendingOperations()
    }
    
    // MARK: - 清理
    deinit {
        monitor.cancel()
    }
}

// MARK: - 待处理操作模型
struct PendingOperation: Codable, Identifiable {
    let id = UUID()
    let type: OperationType
    let entityId: String
    let data: Data?
    let timestamp: Date
    
    enum OperationType: String, Codable {
        case createTrip
        case updateTrip
        case deleteTrip
        case submitFeedback
    }
}

// MARK: - 扩展 TripStore 以支持离线操作
extension TripStore {
    func createTripOffline(destination: String, departureDate: Date, returnDate: Date, travelers: Int, budget: Double? = nil, preferences: [String]? = nil) {
        // 创建临时行程（本地）
        let tempTrip = Trip(
            id: UUID().uuidString,
            destination: destination,
            departureDate: departureDate,
            returnDate: returnDate,
            travelers: travelers,
            budget: budget,
            preferences: preferences ?? [],
            tasks: [],
            isCompleted: false
        )
        
        addTrip(tempTrip)
        
        // 添加到待处理操作
        let request = CreateTripRequest(
            destination: destination,
            departureDate: departureDate,
            returnDate: returnDate,
            travelers: travelers,
            budget: budget,
            preferences: preferences
        )
        
        if let data = try? JSONEncoder().encode(request) {
            let operation = PendingOperation(
                type: .createTrip,
                entityId: tempTrip.id.uuidString,
                data: data,
                timestamp: Date()
            )
            DataSyncManager.shared.addPendingOperation(operation)
        }
    }
    
    func deleteOffline(_ trip: Trip) {
        // 本地删除
        trips.removeAll { $0.id == trip.id }
        saveTrips()
        
        // 添加到待处理操作
        let operation = PendingOperation(
            type: .deleteTrip,
            entityId: trip.id.uuidString,
            data: nil,
            timestamp: Date()
        )
        DataSyncManager.shared.addPendingOperation(operation)
    }
}