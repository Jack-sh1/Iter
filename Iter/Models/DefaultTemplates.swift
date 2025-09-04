//
//  DefaultTemplates.swift
//  Iter
//
//  Created by Assistant on 2025-01-25.
//

import Foundation

// MARK: - 默认模板数据
struct DefaultTemplates {
    
    /// 获取所有默认模板
    static func getAllTemplates() -> [TripTemplate] {
        return [
            createJapanTemplate(),
            createKoreaTemplate(),
            createThailandTemplate(),
            createUSATemplate(),
            createUKTemplate(),
            createFranceTemplate(),
            createItalyTemplate(),
            createSingaporeTemplate(),
            createGermanyTemplate(),
            createAustraliaTemplate(),
            createCanadaTemplate(),
            createSwitzerlandTemplate(),
            createNetherlandsTemplate(),
            createSpainTemplate(),
            createMalaysiaTemplate(),
            createNewZealandTemplate(),
            createNorwayTemplate(),
            createSwedenTemplate(),
            createDenmarkTemplate(),
            createFinlandTemplate()
        ]
    }
    
    // MARK: - 日本模板
    static func createJapanTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理日本签证",
                description: "根据户籍所在地选择领区，准备签证材料并递交申请",
                category: .visa,
                priority: .critical,
                estimatedDays: 15,
                guideContent: "日本签证分为单次、三年多次、五年多次等类型。中国大陆居民需要通过指定旅行社代办。",
                referenceLinks: ["https://www.cn.emb-japan.go.jp/"],
                tips: ["提前预约递交时间", "准备完整的在职证明和银行流水", "酒店预订单可以是可取消的"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "比较不同航空公司价格，选择合适的航班时间",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30,
                guideContent: "建议选择直飞航班，关注春秋、吉祥等廉价航空的促销活动。",
                referenceLinks: ["https://www.skyscanner.com", "https://www.ctrip.com"],
                tips: ["周二周三机票通常较便宜", "提前1-2个月预订", "关注航空公司官网促销"]
            ),
            TaskTemplate(
                title: "预订住宿",
                description: "根据行程安排选择酒店或民宿",
                category: .booking,
                priority: .important,
                estimatedDays: 20,
                guideContent: "日本住宿选择多样，从胶囊旅馆到高端酒店应有尽有。建议选择交通便利的地段。",
                referenceLinks: ["https://www.booking.com", "https://www.airbnb.com"],
                tips: ["新宿、涩谷交通便利", "温泉酒店需提前预订", "民宿体验更地道"]
            )
        ]
        
        return TripTemplate(
            destination: "日本",
            countryCode: "JP",
            tripTypes: [.leisure, .cultural, .business],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "日本旅行完整指南，包含签证、交通、住宿等必要准备事项"
        )
    }
    
    // MARK: - 简化的欧洲模板
    static func createFranceTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "法国", countryCode: "FR", description: "法国旅行模板")
    }
    
    static func createItalyTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "意大利", countryCode: "IT", description: "意大利旅行模板")
    }
    
    static func createGermanyTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "德国", countryCode: "DE", description: "德国旅行模板")
    }
    
    static func createSpainTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "西班牙", countryCode: "ES", description: "西班牙旅行模板")
    }
    
    static func createNetherlandsTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "荷兰", countryCode: "NL", description: "荷兰旅行模板")
    }
    
    static func createSwitzerlandTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "瑞士", countryCode: "CH", description: "瑞士旅行模板")
    }
    
    static func createNorwayTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "挪威", countryCode: "NO", description: "挪威旅行模板")
    }
    
    static func createSwedenTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "瑞典", countryCode: "SE", description: "瑞典旅行模板")
    }
    
    static func createDenmarkTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "丹麦", countryCode: "DK", description: "丹麦旅行模板")
    }
    
    static func createFinlandTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "芬兰", countryCode: "FI", description: "芬兰旅行模板")
    }
    
    // MARK: - 其他主要模板
    static func createKoreaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理韩国签证",
                description: "准备韩国签证申请材料",
                category: .visa,
                priority: .critical,
                estimatedDays: 10
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返韩国的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 25
            )
        ]
        
        return TripTemplate(
            destination: "韩国",
            countryCode: "KR",
            tripTypes: [.leisure, .cultural],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "韩国旅行基础模板"
        )
    }
    
    static func createThailandTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "准备护照",
                description: "确保护照有效期超过6个月",
                category: .visa,
                priority: .critical,
                estimatedDays: 30
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返泰国的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 25
            )
        ]
        
        return TripTemplate(
            destination: "泰国",
            countryCode: "TH",
            tripTypes: [.leisure, .cultural],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "泰国旅行基础模板"
        )
    }
    
    static func createUSATemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理美国签证",
                description: "申请美国B1/B2旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 45
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返美国的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            )
        ]
        
        return TripTemplate(
            destination: "美国",
            countryCode: "US",
            tripTypes: [.leisure, .business],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "美国旅行基础模板"
        )
    }
    
    static func createUKTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理英国签证",
                description: "申请英国旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 20
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返英国的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            )
        ]
        
        return TripTemplate(
            destination: "英国",
            countryCode: "GB",
            tripTypes: [.leisure, .cultural],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "英国旅行基础模板"
        )
    }
    
    static func createSingaporeTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "准备护照",
                description: "确保护照有效期超过6个月",
                category: .visa,
                priority: .critical,
                estimatedDays: 30
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返新加坡的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 25
            )
        ]
        
        return TripTemplate(
            destination: "新加坡",
            countryCode: "SG",
            tripTypes: [.leisure, .business],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "新加坡旅行基础模板"
        )
    }
    
    static func createAustraliaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理澳大利亚签证",
                description: "申请澳大利亚旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 15
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返澳大利亚的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            )
        ]
        
        return TripTemplate(
            destination: "澳大利亚",
            countryCode: "AU",
            tripTypes: [.leisure, .adventure],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "澳大利亚旅行基础模板"
        )
    }
    
    static func createCanadaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理加拿大签证",
                description: "申请加拿大旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 20
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返加拿大的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            )
        ]
        
        return TripTemplate(
            destination: "加拿大",
            countryCode: "CA",
            tripTypes: [.leisure, .adventure],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "加拿大旅行基础模板"
        )
    }
    
    static func createMalaysiaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "准备护照",
                description: "确保护照有效期超过6个月",
                category: .visa,
                priority: .critical,
                estimatedDays: 30
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返马来西亚的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 25
            )
        ]
        
        return TripTemplate(
            destination: "马来西亚",
            countryCode: "MY",
            tripTypes: [.leisure, .cultural],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "马来西亚旅行基础模板"
        )
    }
    
    static func createNewZealandTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理新西兰签证",
                description: "申请新西兰旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 15
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返新西兰的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            )
        ]
        
        return TripTemplate(
            destination: "新西兰",
            countryCode: "NZ",
            tripTypes: [.leisure, .adventure],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: "新西兰旅行基础模板"
        )
    }
    
    // MARK: - 通用欧洲模板
    private static func createEuropeTemplate(destination: String, countryCode: String, description: String) -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理申根签证",
                description: "申请申根区旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 15
            ),
            TaskTemplate(
                title: "预订机票",
                description: "预订往返欧洲的机票",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30
            ),
            TaskTemplate(
                title: "预订住宿",
                description: "预订酒店或民宿",
                category: .booking,
                priority: .important,
                estimatedDays: 20
            )
        ]
        
        return TripTemplate(
            destination: destination,
            countryCode: countryCode,
            tripTypes: [.leisure, .cultural],
            departureNationalities: [.chinese],
            taskTemplates: tasks,
            createdAt: Date(),
            updatedAt: Date(),
            templateVersion: "1.0",
            isActive: true,
            description: description
        )
    }
}