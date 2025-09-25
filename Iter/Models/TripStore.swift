//
//  TripStore.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation
import SwiftUI

class TripStore: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let userDefaults = UserDefaults.standard
    private let tripsKey = "SavedTrips"
    
    init() {
        loadTrips()
    }
    
    // MARK: - 从服务器获取行程
    func fetchTrips() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let tripListResponse = try await NetworkManager.shared.fetchTrips()
            
            await MainActor.run {
                self.trips = tripListResponse.trips
                self.saveTrips() // 缓存到本地
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                if let networkError = error as? NetworkError {
                    self.errorMessage = networkError.localizedDescription
                } else {
                    self.errorMessage = "获取行程失败，请稍后重试"
                }
                self.isLoading = false
            }
        }
    }
    
    // MARK: - 创建新行程
    func createTrip(destination: String, departureDate: Date, returnDate: Date, travelers: Int, budget: Double? = nil, preferences: [String]? = nil) async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        let request = CreateTripRequest(
            destination: destination,
            departureDate: departureDate,
            returnDate: returnDate,
            travelers: travelers,
            budget: budget,
            preferences: preferences
        )
        
        do {
            let newTrip = try await NetworkManager.shared.createTrip(request)
            
            await MainActor.run {
                self.trips.append(newTrip)
                self.saveTrips()
                self.isLoading = false
            }
            return true
        } catch {
            await MainActor.run {
                if let networkError = error as? NetworkError {
                    self.errorMessage = networkError.localizedDescription
                } else {
                    self.errorMessage = "创建行程失败，请稍后重试"
                }
                self.isLoading = false
            }
            return false
        }
    }
    
    // MARK: - 更新行程
    func updateTrip(_ trip: Trip, destination: String? = nil, departureDate: Date? = nil, returnDate: Date? = nil, travelers: Int? = nil, budget: Double? = nil, preferences: [String]? = nil) async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        let request = UpdateTripRequest(
            destination: destination,
            departureDate: departureDate,
            returnDate: returnDate,
            travelers: travelers,
            budget: budget,
            preferences: preferences
        )
        
        do {
            let updatedTrip = try await NetworkManager.shared.updateTrip(id: trip.id, request: request)
            
            await MainActor.run {
                if let index = self.trips.firstIndex(where: { $0.id == trip.id }) {
                    self.trips[index] = updatedTrip
                    self.saveTrips()
                }
                self.isLoading = false
            }
            return true
        } catch {
            await MainActor.run {
                if let networkError = error as? NetworkError {
                    self.errorMessage = networkError.localizedDescription
                } else {
                    self.errorMessage = "更新行程失败，请稍后重试"
                }
                self.isLoading = false
            }
            return false
        }
    }
    
    // MARK: - 删除行程
    func deleteTrip(_ trip: Trip) async -> Bool {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            try await NetworkManager.shared.deleteTrip(id: trip.id)
            
            await MainActor.run {
                self.trips.removeAll { $0.id == trip.id }
                self.saveTrips()
                self.isLoading = false
            }
            return true
        } catch {
            await MainActor.run {
                if let networkError = error as? NetworkError {
                    self.errorMessage = networkError.localizedDescription
                } else {
                    self.errorMessage = "删除行程失败，请稍后重试"
                }
                self.isLoading = false
            }
            return false
        }
    }
    
    // MARK: - 本地数据管理（用于缓存和离线支持）
    
    // 添加新行程（本地）
    func addTrip(_ trip: Trip) {
        trips.append(trip)
        saveTrips()
    }
    
    // 保存到本地存储
    func saveTrips() {
        if let encoded = try? JSONEncoder().encode(trips) {
            userDefaults.set(encoded, forKey: tripsKey)
        }
        
        // 同时缓存到文件系统
        CacheManager.shared.cacheTrips(trips)
    }
    
    // 从本地存储加载
    private func loadTrips() {
        if let data = userDefaults.data(forKey: tripsKey),
           let decoded = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = decoded
        } else {
            // 如果本地没有数据，尝试从缓存加载
            loadFromCacheIfNeeded()
        }
    }
    
    func loadFromCacheIfNeeded() {
        // 如果没有网络连接或数据为空，尝试从缓存加载
        if !DataSyncManager.shared.isOnline || trips.isEmpty {
            if let cachedTrips = CacheManager.shared.getCachedTrips() {
                self.trips = cachedTrips
            }
        }
    }
    
    // 获取即将到来的行程
    var upcomingTrips: [Trip] {
        return trips.filter { $0.daysUntilDeparture >= 0 }
                   .sorted { $0.departureDate < $1.departureDate }
    }
    
    // 获取过去的行程
    var pastTrips: [Trip] {
        return trips.filter { $0.daysUntilDeparture < 0 }
                   .sorted { $0.departureDate > $1.departureDate }
    }
}