//
//  CacheManager.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation

class CacheManager {
    static let shared = CacheManager()
    
    private let userDefaults = UserDefaults.standard
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    private init() {
        // 创建缓存目录
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        cacheDirectory = documentsPath.appendingPathComponent("Cache")
        
        if !fileManager.fileExists(atPath: cacheDirectory.path) {
            try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - 通用缓存方法
    func cache<T: Codable>(_ object: T, forKey key: String, expirationTime: TimeInterval = 3600) {
        let cacheItem = CacheItem(data: object, expirationDate: Date().addingTimeInterval(expirationTime))
        
        do {
            let encoded = try JSONEncoder().encode(cacheItem)
            let fileURL = cacheDirectory.appendingPathComponent("\(key).cache")
            try encoded.write(to: fileURL)
        } catch {
            print("缓存失败: \(error)")
        }
    }
    
    func getCached<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        let fileURL = cacheDirectory.appendingPathComponent("\(key).cache")
        
        guard fileManager.fileExists(atPath: fileURL.path) else { return nil }
        
        do {
            let data = try Data(contentsOf: fileURL)
            let cacheItem = try JSONDecoder().decode(CacheItem<T>.self, from: data)
            
            // 检查是否过期
            if cacheItem.expirationDate > Date() {
                return cacheItem.data
            } else {
                // 删除过期缓存
                try? fileManager.removeItem(at: fileURL)
                return nil
            }
        } catch {
            print("读取缓存失败: \(error)")
            return nil
        }
    }
    
    // MARK: - 行程相关缓存
    func cacheTrips(_ trips: [Trip]) {
        cache(trips, forKey: "trips", expirationTime: 1800) // 30分钟
    }
    
    func getCachedTrips() -> [Trip]? {
        return getCached([Trip].self, forKey: "trips")
    }
    
    // MARK: - 模板缓存
    func cacheTemplates(_ templates: [TripTemplate]) {
        cache(templates, forKey: "templates", expirationTime: 86400) // 24小时
    }
    
    func getCachedTemplates() -> [TripTemplate]? {
        return getCached([TripTemplate].self, forKey: "templates")
    }
    
    // MARK: - 用户数据缓存
    func cacheUserProfile(_ user: User) {
        cache(user, forKey: "user_profile", expirationTime: 3600) // 1小时
    }
    
    func getCachedUserProfile() -> User? {
        return getCached(User.self, forKey: "user_profile")
    }
    
    // MARK: - 清理缓存
    func clearCache() {
        do {
            let files = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
            for file in files {
                try fileManager.removeItem(at: file)
            }
        } catch {
            print("清理缓存失败: \(error)")
        }
    }
    
    func clearExpiredCache() {
        do {
            let files = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil)
            for file in files {
                if let data = try? Data(contentsOf: file),
                   let cacheItem = try? JSONDecoder().decode(CacheItem<Data>.self, from: data),
                   cacheItem.expirationDate <= Date() {
                    try fileManager.removeItem(at: file)
                }
            }
        } catch {
            print("清理过期缓存失败: \(error)")
        }
    }
    
    // MARK: - 缓存大小管理
    func getCacheSize() -> Int64 {
        var totalSize: Int64 = 0
        
        do {
            let files = try fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey])
            for file in files {
                let attributes = try file.resourceValues(forKeys: [.fileSizeKey])
                totalSize += Int64(attributes.fileSize ?? 0)
            }
        } catch {
            print("计算缓存大小失败: \(error)")
        }
        
        return totalSize
    }
}

// MARK: - 缓存项模型
private struct CacheItem<T: Codable>: Codable {
    let data: T
    let expirationDate: Date
}

// MARK: - 扩展 TripStore 以支持缓存
extension TripStore {
    func saveTripsCached() {
        // 保存到 UserDefaults
        if let encoded = try? JSONEncoder().encode(trips) {
            UserDefaults.standard.set(encoded, forKey: "SavedTrips")
        }
        
        // 同时缓存到文件系统
        CacheManager.shared.cacheTrips(trips)
    }
}