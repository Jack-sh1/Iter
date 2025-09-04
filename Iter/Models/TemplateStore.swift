//
//  TemplateStore.swift
//  Iter
//
//  Created by Assistant on 2025-01-25.
//

import Foundation
import SwiftUI

// MARK: - 模板存储管理类
@MainActor
class TemplateStore: ObservableObject {
    @Published var tripTemplates: [TripTemplate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let userDefaults = UserDefaults.standard
    private let templatesKey = "saved_trip_templates"
    
    // 单例模式
    static let shared = TemplateStore()
    
    private init() {
        loadTemplates()
        initializeDefaultTemplates()
    }
    
    // MARK: - 数据持久化
    
    /// 保存模板到本地存储
    private func saveTemplates() {
        do {
            let data = try JSONEncoder().encode(tripTemplates)
            userDefaults.set(data, forKey: templatesKey)
        } catch {
            print("保存模板失败: \(error.localizedDescription)")
            errorMessage = "保存模板失败"
        }
    }
    
    /// 从本地存储加载模板
    private func loadTemplates() {
        guard let data = userDefaults.data(forKey: templatesKey) else {
            return
        }
        
        do {
            tripTemplates = try JSONDecoder().decode([TripTemplate].self, from: data)
        } catch {
            print("加载模板失败: \(error.localizedDescription)")
            errorMessage = "加载模板失败"
        }
    }
    
    // MARK: - 模板管理
    
    /// 添加新模板
    func addTemplate(_ template: TripTemplate) {
        tripTemplates.append(template)
        saveTemplates()
    }
    
    /// 更新模板
    func updateTemplate(_ template: TripTemplate) {
        if let index = tripTemplates.firstIndex(where: { $0.id == template.id }) {
            tripTemplates[index] = template
            saveTemplates()
        }
    }
    
    /// 删除模板
    func deleteTemplate(_ template: TripTemplate) {
        tripTemplates.removeAll { $0.id == template.id }
        saveTemplates()
    }
    
    /// 批量添加模板
    func addTemplates(_ templates: [TripTemplate]) {
        tripTemplates.append(contentsOf: templates)
        saveTemplates()
    }
    
    // MARK: - 模板查询
    
    /// 根据目的地查找模板
    func findTemplates(for destination: String) -> [TripTemplate] {
        return tripTemplates.filter { template in
            template.isActive && 
            (template.destination.localizedCaseInsensitiveContains(destination) ||
             template.countryCode.localizedCaseInsensitiveContains(destination))
        }
    }
    
    /// 根据国家代码查找模板
    func findTemplates(for countryCode: String) -> [TripTemplate] {
        return tripTemplates.filter { template in
            template.isActive && template.countryCode.lowercased() == countryCode.lowercased()
        }
    }
    
    /// 根据条件匹配模板
    func findTemplates(matching criteria: TemplateMatchCriteria) -> [TripTemplate] {
        return tripTemplates.filter { $0.matches(criteria: criteria) }
    }
    
    /// 获取最佳匹配模板
    func getBestMatchTemplate(for destination: String, tripType: TripType? = nil, departureNationality: DepartureNationality? = nil) -> TripTemplate? {
        let criteria = TemplateMatchCriteria(
            destination: destination,
            tripType: tripType,
            departureNationality: departureNationality
        )
        
        let matchingTemplates = findTemplates(matching: criteria)
        
        // 使用智能匹配算法
        return findBestMatchUsingAlgorithm(destination: destination, candidates: matchingTemplates, tripType: tripType, departureNationality: departureNationality)
    }
    
    /// 获取最佳匹配模板（使用匹配条件）
    func getBestMatchTemplate(for criteria: TemplateMatchCriteria) -> TripTemplate? {
        let matchingTemplates = findTemplates(matching: criteria)
        
        // 使用智能匹配算法
        return findBestMatchUsingAlgorithm(destination: criteria.destination, candidates: matchingTemplates, tripType: criteria.tripType, departureNationality: criteria.departureNationality)
    }
    
    /// 智能模板匹配算法
    private func findBestMatchUsingAlgorithm(destination: String, candidates: [TripTemplate], tripType: TripType?, departureNationality: DepartureNationality?) -> TripTemplate? {
        guard !candidates.isEmpty else {
            // 如果没有直接匹配，尝试模糊匹配
            return findFuzzyMatch(for: destination)
        }
        
        // 计算每个候选模板的匹配分数
        let scoredTemplates = candidates.map { template in
            (template: template, score: calculateMatchScore(template: template, destination: destination, tripType: tripType, departureNationality: departureNationality))
        }
        
        // 返回得分最高的模板
        return scoredTemplates.max(by: { $0.score < $1.score })?.template
    }
    
    /// 计算模板匹配分数
    private func calculateMatchScore(template: TripTemplate, destination: String, tripType: TripType?, departureNationality: DepartureNationality?) -> Int {
        var score = 0
        
        // 目的地匹配分数 (最高权重)
        if template.destination.localizedCaseInsensitiveEquals(destination) {
            score += 100 // 完全匹配
        } else if template.destination.localizedCaseInsensitiveContains(destination) {
            score += 80 // 包含匹配
        } else if destination.localizedCaseInsensitiveContains(template.destination) {
            score += 60 // 反向包含
        }
        
        // 旅行类型匹配分数
        if let tripType = tripType {
            if template.tripTypes.contains(tripType) {
                score += 30
            }
            // 如果模板支持自由行，给予额外分数（通用性）
            if template.tripTypes.contains(.freeTravel) {
                score += 10
            }
        }
        
        // 出发地国籍匹配分数
        if let nationality = departureNationality {
            if template.departureNationalities.contains(nationality) {
                score += 20
            }
            // 如果模板支持中国大陆，给予额外分数（通用性）
            if template.departureNationalities.contains(.chinaMainland) {
                score += 5
            }
        }
        
        // 模板质量分数
        score += template.taskTemplates.count // 任务数量
        score += template.isActive ? 10 : 0 // 活跃状态
        
        return score
    }
    
    /// 模糊匹配算法
    private func findFuzzyMatch(for destination: String) -> TripTemplate? {
        let allTemplates = getActiveTemplates()
        
        // 尝试关键词匹配
        let keywords = extractKeywords(from: destination)
        
        for keyword in keywords {
            if let match = allTemplates.first(where: { template in
                template.destination.localizedCaseInsensitiveContains(keyword) ||
                template.countryCode.localizedCaseInsensitiveContains(keyword)
            }) {
                return match
            }
        }
        
        // 尝试地区匹配
        return findRegionalMatch(for: destination, templates: allTemplates)
    }
    
    /// 提取关键词
    private func extractKeywords(from destination: String) -> [String] {
        let commonSeparators = CharacterSet(charactersIn: " ,-、，")
        return destination.components(separatedBy: commonSeparators)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && $0.count > 1 }
    }
    
    /// 地区匹配
    private func findRegionalMatch(for destination: String, templates: [TripTemplate]) -> TripTemplate? {
        // 定义地区映射
        let regionMappings: [String: [String]] = [
            "欧洲": ["法国", "德国", "意大利", "西班牙", "英国", "荷兰", "瑞士"],
            "东南亚": ["泰国", "新加坡", "马来西亚"],
            "东亚": ["日本", "韩国"],
            "北美": ["美国", "加拿大"],
            "大洋洲": ["澳大利亚", "新西兰"],
            "北欧": ["挪威", "瑞典", "丹麦", "芬兰"]
        ]
        
        for (region, countries) in regionMappings {
            if destination.localizedCaseInsensitiveContains(region) {
                // 返回该地区的第一个可用模板
                for country in countries {
                    if let template = templates.first(where: { $0.destination.contains(country) }) {
                        return template
                    }
                }
            }
        }
        
        return nil
    }
    
    /// 获取所有活跃模板
    func getActiveTemplates() -> [TripTemplate] {
        return tripTemplates.filter { $0.isActive }
    }
    
    /// 获取热门目的地模板
    func getPopularDestinationTemplates() -> [TripTemplate] {
        let popularDestinations = ["日本", "韩国", "泰国", "美国", "英国", "法国", "意大利", "新加坡"]
        return tripTemplates.filter { template in
            template.isActive && popularDestinations.contains { popular in
                template.destination.contains(popular)
            }
        }
    }
    
    // MARK: - 模板统计
    
    /// 获取模板统计信息
    func getTemplateStats() -> (total: Int, active: Int, destinations: Int) {
        let total = tripTemplates.count
        let active = tripTemplates.filter { $0.isActive }.count
        let destinations = Set(tripTemplates.map { $0.destination }).count
        
        return (total: total, active: active, destinations: destinations)
    }
    
    // MARK: - 任务模板操作
    
    /// 从模板创建实际任务
    func createTasksFromTemplate(_ template: TripTemplate, for trip: Trip) -> [Task] {
        return template.taskTemplates.map { taskTemplate in
            Task(
                title: taskTemplate.title,
                description: taskTemplate.description,
                isCompleted: false,
                dueDate: calculateDueDate(for: taskTemplate, tripStartDate: trip.startDate),
                priority: mapPriorityToTaskPriority(taskTemplate.priority),
                category: taskTemplate.category.rawValue,
                tripId: trip.id
            )
        }
    }
    
    /// 计算任务截止日期
    private func calculateDueDate(for taskTemplate: TaskTemplate, tripStartDate: Date) -> Date? {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: -taskTemplate.estimatedDays, to: tripStartDate)
    }
    
    /// 映射模板优先级到任务优先级
    private func mapPriorityToTaskPriority(_ templatePriority: TemplatePriority) -> String {
        switch templatePriority {
        case .critical:
            return "高"
        case .important:
            return "中"
        case .recommended, .optional:
            return "低"
        }
    }
    
    // MARK: - 初始化默认模板
    
    /// 初始化默认模板数据
    private func initializeDefaultTemplates() {
        // 如果已有模板数据，则不重复初始化
        if !tripTemplates.isEmpty {
            return
        }
        
        isLoading = true
        
        // 异步加载默认模板
        Task {
            await loadDefaultTemplates()
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    /// 异步加载默认模板
    private func loadDefaultTemplates() async {
        let defaultTemplates = createDefaultTemplates()
        
        await MainActor.run {
            self.addTemplates(defaultTemplates)
        }
    }
    
    /// 创建默认模板数据
    private func createDefaultTemplates() -> [TripTemplate] {
        return DefaultTemplates.getAllTemplates()
    }
    
    // MARK: - 搜索和过滤
    
    /// 搜索模板
    func searchTemplates(query: String) -> [TripTemplate] {
        guard !query.isEmpty else {
            return getActiveTemplates()
        }
        
        return tripTemplates.filter { template in
            template.isActive && (
                template.destination.localizedCaseInsensitiveContains(query) ||
                template.countryCode.localizedCaseInsensitiveContains(query) ||
                template.description?.localizedCaseInsensitiveContains(query) == true
            )
        }
    }
    
    /// 按旅行类型过滤模板
    func filterTemplates(by tripType: TripType) -> [TripTemplate] {
        return tripTemplates.filter { template in
            template.isActive && template.tripTypes.contains(tripType)
        }
    }
    
    /// 按出发地国籍过滤模板
    func filterTemplates(by nationality: DepartureNationality) -> [TripTemplate] {
        return tripTemplates.filter { template in
            template.isActive && template.departureNationalities.contains(nationality)
        }
    }
}

// MARK: - 字符串扩展
extension String {
    func localizedCaseInsensitiveEquals(_ other: String) -> Bool {
        return self.localizedCaseInsensitiveCompare(other) == .orderedSame
    }
}