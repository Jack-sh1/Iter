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
    
    private let userDefaults = UserDefaults.standard
    private let tripsKey = "SavedTrips"
    
    init() {
        loadTrips()
    }
    
    // 添加新行程
    func addTrip(_ trip: Trip) {
        trips.append(trip)
        saveTrips()
    }
    
    // 删除行程
    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
        saveTrips()
    }
    
    // 保存到本地存储
    private func saveTrips() {
        if let encoded = try? JSONEncoder().encode(trips) {
            userDefaults.set(encoded, forKey: tripsKey)
        }
    }
    
    // 从本地存储加载
    private func loadTrips() {
        if let data = userDefaults.data(forKey: tripsKey),
           let decoded = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = decoded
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