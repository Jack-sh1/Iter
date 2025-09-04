//
//  TripTemplate.swift
//  Iter
//
//  Created by Assistant on 2025-01-25.
//

import Foundation

// MARK: - 旅行类型枚举
enum TripType: String, CaseIterable, Codable {
    case freeTravel = "自由行"
    case familyTravel = "亲子游"
    case businessTravel = "商务出行"
    case groupTravel = "团体游"
    case backpacking = "背包客"
    case luxury = "奢华游"
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - 出发地国籍枚举
enum DepartureNationality: String, CaseIterable, Codable {
    case chinaMainland = "中国大陆"
    case chinaHongKong = "中国香港"
    case chinaMacao = "中国澳门"
    case chinaTaiwan = "中国台湾"
    case singapore = "新加坡"
    case malaysia = "马来西亚"
    case usa = "美国"
    case canada = "加拿大"
    case uk = "英国"
    case australia = "澳大利亚"
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - 模板任务优先级枚举
enum TemplatePriority: String, CaseIterable, Codable {
    case critical = "必须完成"
    case important = "重要"
    case recommended = "建议完成"
    case optional = "可选"
    
    var displayName: String {
        return self.rawValue
    }
    
    var sortOrder: Int {
        switch self {
        case .critical: return 0
        case .important: return 1
        case .recommended: return 2
        case .optional: return 3
        }
    }
    
    // 转换为Task的TaskPriority
    var toTaskPriority: TaskPriority {
        switch self {
        case .critical, .important: return .high
        case .recommended: return .medium
        case .optional: return .low
        }
    }
}

// MARK: - 任务类别枚举
enum TaskCategory: String, CaseIterable, Codable {
    case visa = "签证证件"
    case booking = "预订住宿"
    case transportation = "交通出行"
    case insurance = "保险医疗"
    case finance = "财务准备"
    case packing = "行李打包"
    case communication = "通讯网络"
    case emergency = "应急准备"
    case culture = "文化了解"
    case shopping = "购物指南"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .visa: return "doc.text.fill"
        case .booking: return "bed.double.fill"
        case .transportation: return "airplane"
        case .insurance: return "cross.fill"
        case .finance: return "creditcard.fill"
        case .packing: return "bag.fill"
        case .communication: return "wifi"
        case .emergency: return "exclamationmark.triangle.fill"
        case .culture: return "book.fill"
        case .shopping: return "bag.badge.plus"
        }
    }
}

// MARK: - 任务模板数据结构
struct TaskTemplate: Identifiable, Codable {
    var id = UUID()
    let title: String
    let description: String
    let category: TaskCategory
    let priority: TemplatePriority
    let estimatedDays: Int // 建议提前多少天完成
    let guideContent: String? // 详细指南内容
    let referenceLinks: [String] // 参考链接
    let tips: [String] // 实用小贴士
    
    init(title: String, description: String, category: TaskCategory, priority: TemplatePriority, estimatedDays: Int, guideContent: String? = nil, referenceLinks: [String] = [], tips: [String] = []) {
        self.title = title
        self.description = description
        self.category = category
        self.priority = priority
        self.estimatedDays = estimatedDays
        self.guideContent = guideContent
        self.referenceLinks = referenceLinks
        self.tips = tips
    }
}

// MARK: - 行程模板结构体
struct TripTemplate: Identifiable, Codable {
    var id = UUID()
    let destination: String // 目的地
    let countryCode: String // 国家代码
    let tripTypes: [TripType] // 适用的旅行类型
    let departureNationalities: [DepartureNationality] // 适用的出发地国籍
    let taskTemplates: [TaskTemplate] // 任务模板列表
    let createdAt: Date
    let updatedAt: Date
    
    // 模板元数据
    let templateVersion: String
    let isActive: Bool
    let description: String?
    
    init(destination: String, countryCode: String, tripTypes: [TripType] = [.freeTravel], departureNationalities: [DepartureNationality] = [.chinaMainland], taskTemplates: [TaskTemplate], description: String? = nil, templateVersion: String = "1.0", isActive: Bool = true) {
        self.destination = destination
        self.countryCode = countryCode
        self.tripTypes = tripTypes
        self.departureNationalities = departureNationalities
        self.taskTemplates = taskTemplates
        self.description = description
        self.templateVersion = templateVersion
        self.isActive = isActive
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - 模板匹配条件
struct TemplateMatchCriteria {
    let destination: String?
    let countryCode: String?
    let tripType: TripType?
    let departureNationality: DepartureNationality?
    
    init(destination: String? = nil, countryCode: String? = nil, tripType: TripType? = nil, departureNationality: DepartureNationality? = nil) {
        self.destination = destination
        self.countryCode = countryCode
        self.tripType = tripType
        self.departureNationality = departureNationality
    }
}

// MARK: - 扩展方法
extension TripTemplate {
    // 获取按优先级排序的任务模板
    var sortedTaskTemplates: [TaskTemplate] {
        return taskTemplates.sorted { (task1, task2) in
            if task1.priority.sortOrder != task2.priority.sortOrder {
                return task1.priority.sortOrder < task2.priority.sortOrder
            }
            return task1.estimatedDays > task2.estimatedDays
        }
    }
    
    // 获取特定类别的任务模板
    func taskTemplates(for category: TaskCategory) -> [TaskTemplate] {
        return taskTemplates.filter { $0.category == category }
    }
    
    // 获取指定优先级的任务模板
    func taskTemplates(for priority: TemplatePriority) -> [TaskTemplate] {
        return taskTemplates.filter { $0.priority == priority }
    }
    
    // 检查是否匹配指定条件
    func matches(criteria: TemplateMatchCriteria) -> Bool {
        if let destination = criteria.destination {
            if !self.destination.localizedCaseInsensitiveContains(destination) {
                return false
            }
        }
        
        if let countryCode = criteria.countryCode {
            if self.countryCode.lowercased() != countryCode.lowercased() {
                return false
            }
        }
        
        if let tripType = criteria.tripType {
            if !self.tripTypes.contains(tripType) {
                return false
            }
        }
        
        if let departureNationality = criteria.departureNationality {
            if !self.departureNationalities.contains(departureNationality) {
                return false
            }
        }
        
        return isActive
    }
}