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
            ),
            TaskTemplate(
                title: "购买旅游保险",
                description: "购买涵盖医疗、意外的旅游保险",
                category: .insurance,
                priority: .important,
                estimatedDays: 7,
                guideContent: "日本医疗费用较高，建议购买保额充足的旅游保险。",
                referenceLinks: [],
                tips: ["选择知名保险公司", "确认保障范围", "保留保险单据"]
            ),
            TaskTemplate(
                title: "兑换日元",
                description: "在银行或机场兑换日元现金",
                category: .finance,
                priority: .important,
                estimatedDays: 3,
                guideContent: "日本仍是现金社会，建议携带足够现金。也可办理银联卡在当地取现。",
                referenceLinks: [],
                tips: ["银行汇率通常更优", "准备一些小面额现金", "7-Eleven可用银联卡取现"]
            ),
            TaskTemplate(
                title: "办理国际漫游或购买上网卡",
                description: "确保在日本能够正常使用网络",
                category: .communication,
                priority: .recommended,
                estimatedDays: 3,
                guideContent: "可选择国际漫游、租赁WiFi设备或购买当地SIM卡。",
                referenceLinks: [],
                tips: ["机场有WiFi租赁服务", "便利店可购买预付费SIM卡", "Google翻译离线包很有用"]
            ),
            TaskTemplate(
                title: "下载实用APP",
                description: "下载Google翻译、Google地图、换乘案内等APP",
                category: .communication,
                priority: .recommended,
                estimatedDays: 1,
                guideContent: "推荐APP：Google翻译、Google地图、换乘案内、Tabelog、Gurunavi",
                referenceLinks: [],
                tips: ["提前下载离线地图", "学习基本日语问候语", "保存重要地址的日文版本"]
            ),
            TaskTemplate(
                title: "准备行李",
                description: "根据季节和行程准备合适的衣物和用品",
                category: .packing,
                priority: .recommended,
                estimatedDays: 2,
                guideContent: "日本四季分明，需根据季节准备衣物。春季赏樱、秋季赏枫需要轻便外套。",
                referenceLinks: [],
                tips: ["带上便携雨伞", "准备舒适的步行鞋", "带上充电宝和转换插头"]
            )
        ]
        
        return TripTemplate(
            destination: "日本",
            countryCode: "JP",
            tripTypes: [.freeTravel, .familyTravel, .groupTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong, .chinaTaiwan],
            taskTemplates: tasks,
            description: "日本旅游完整准备清单，包含签证、交通、住宿等各方面准备事项"
        )
    }
    
    // MARK: - 韩国模板
    static func createKoreaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "办理韩国签证",
                description: "准备韩国签证材料并递交申请",
                category: .visa,
                priority: .critical,
                estimatedDays: 10,
                guideContent: "中国公民可申请韩国单次或多次签证，济州岛免签。",
                referenceLinks: ["http://chn.mofa.go.kr/"],
                tips: ["济州岛免签停留30天", "首尔等地需要签证", "准备详细行程单"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "选择合适的航班前往韩国",
                category: .transportation,
                priority: .critical,
                estimatedDays: 25,
                guideContent: "中韩航线选择丰富，飞行时间约2-3小时。",
                referenceLinks: [],
                tips: ["春秋航空经常有促销", "仁川机场交通便利", "金浦机场距离市区更近"]
            ),
            TaskTemplate(
                title: "预订住宿",
                description: "选择明洞、江南等热门区域的住宿",
                category: .booking,
                priority: .important,
                estimatedDays: 15,
                guideContent: "明洞购物方便，江南区现代化程度高，弘大适合年轻人。",
                referenceLinks: [],
                tips: ["明洞交通购物便利", "江南区高端酒店多", "弘大夜生活丰富"]
            ),
            TaskTemplate(
                title: "兑换韩元",
                description: "准备韩元现金或银联卡",
                category: .finance,
                priority: .important,
                estimatedDays: 3,
                guideContent: "韩国支持银联卡和移动支付，但仍建议携带现金。",
                referenceLinks: [],
                tips: ["明洞有很多换钱所", "汇率比银行更优", "大部分地方支持银联卡"]
            ),
            TaskTemplate(
                title: "下载韩国旅游APP",
                description: "下载地图、翻译、美食推荐等实用APP",
                category: .communication,
                priority: .recommended,
                estimatedDays: 1,
                guideContent: "推荐APP：Papago翻译、Citymapper、MangoPlate美食",
                referenceLinks: [],
                tips: ["Papago翻译比Google更准确", "学习基本韩语", "下载地铁线路图"]
            )
        ]
        
        return TripTemplate(
            destination: "韩国",
            countryCode: "KR",
            tripTypes: [.freeTravel, .familyTravel, .shopping],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "韩国旅游准备指南，包含签证、购物、美食等实用信息"
        )
    }
    
    // MARK: - 泰国模板
    static func createThailandTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "确认签证政策",
                description: "查看最新的泰国签证政策和免签政策",
                category: .visa,
                priority: .critical,
                estimatedDays: 7,
                guideContent: "中国公民可免签入境泰国30天，或申请旅游签证停留60天。",
                referenceLinks: ["https://www.thaiembassy.org/"],
                tips: ["免签需要返程机票", "入境时需携带现金", "护照有效期需6个月以上"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "选择直飞或转机航班前往泰国",
                category: .transportation,
                priority: .critical,
                estimatedDays: 30,
                guideContent: "曼谷、普吉岛、清迈都有直飞航班，亚航等廉价航空选择多。",
                referenceLinks: [],
                tips: ["亚航促销频繁", "注意行李额度", "提前选座"]
            ),
            TaskTemplate(
                title: "预订住宿",
                description: "根据行程选择海滩度假村或市区酒店",
                category: .booking,
                priority: .important,
                estimatedDays: 20,
                guideContent: "泰国住宿性价比高，从背包客旅馆到奢华度假村应有尽有。",
                referenceLinks: [],
                tips: ["海滩酒店提前预订", "市区交通便利", "查看酒店评价"]
            ),
            TaskTemplate(
                title: "准备防晒用品",
                description: "购买高倍数防晒霜和防晒衣物",
                category: .packing,
                priority: .important,
                estimatedDays: 3,
                guideContent: "泰国阳光强烈，需要做好防晒措施。",
                referenceLinks: [],
                tips: ["SPF50+防晒霜", "带上帽子和墨镜", "轻薄长袖防晒衣"]
            ),
            TaskTemplate(
                title: "兑换泰铢",
                description: "准备泰铢现金，了解当地支付方式",
                category: .finance,
                priority: .recommended,
                estimatedDays: 3,
                guideContent: "泰国主要使用现金，银联卡在ATM取现很方便。",
                referenceLinks: [],
                tips: ["机场汇率较差", "市区换钱所汇率更好", "小费文化需准备零钱"]
            )
        ]
        
        return TripTemplate(
            destination: "泰国",
            countryCode: "TH",
            tripTypes: [.freeTravel, .familyTravel, .backpacking],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "泰国旅游准备指南，适合海滩度假和文化体验"
        )
    }
    
    // MARK: - 美国模板
    static func createUSATemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请美国签证",
                description: "准备DS-160表格，预约面试，准备面试材料",
                category: .visa,
                priority: .critical,
                estimatedDays: 45,
                guideContent: "美国B1/B2签证需要面试，准备充分的材料和诚实的回答很重要。",
                referenceLinks: ["https://travel.state.gov/"],
                tips: ["提前预约面试时间", "准备英文行程单", "携带完整的支持材料"]
            ),
            TaskTemplate(
                title: "申请EVUS登记",
                description: "持有10年签证需要在EVUS系统登记",
                category: .visa,
                priority: .critical,
                estimatedDays: 3,
                guideContent: "EVUS登记每两年或换护照后需要更新一次。",
                referenceLinks: ["https://www.evus.gov/"],
                tips: ["出发前72小时完成", "保存登记确认号", "免费官方网站"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "选择合适的跨太平洋航班",
                category: .transportation,
                priority: .critical,
                estimatedDays: 60,
                guideContent: "中美航线选择丰富，建议选择直飞航班减少转机麻烦。",
                referenceLinks: [],
                tips: ["提前2-3个月预订", "注意时差调整", "选择可退改签机票"]
            ),
            TaskTemplate(
                title: "购买旅游保险",
                description: "购买涵盖医疗费用的旅游保险",
                category: .insurance,
                priority: .critical,
                estimatedDays: 7,
                guideContent: "美国医疗费用极高，旅游保险必不可少。",
                referenceLinks: [],
                tips: ["选择高保额医疗险", "确认保障范围", "保留保险凭证"]
            ),
            TaskTemplate(
                title: "准备信用卡",
                description: "办理VISA或MasterCard信用卡",
                category: .finance,
                priority: .important,
                estimatedDays: 14,
                guideContent: "美国广泛使用信用卡，现金使用较少。",
                referenceLinks: [],
                tips: ["通知银行出境计划", "准备备用卡", "了解汇率和手续费"]
            )
        ]
        
        return TripTemplate(
            destination: "美国",
            countryCode: "US",
            tripTypes: [.freeTravel, .familyTravel, .businessTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "美国旅游完整准备指南，包含签证、保险等重要事项"
        )
    }
    
    // MARK: - 英国模板
    static func createUKTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请英国签证",
                description: "准备英国旅游签证申请材料",
                category: .visa,
                priority: .critical,
                estimatedDays: 21,
                guideContent: "英国标准访客签证允许停留6个月，需要提供详细的行程和财力证明。",
                referenceLinks: ["https://www.gov.uk/"],
                tips: ["预约生物识别采集", "准备英文材料", "提供真实信息"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "选择前往伦敦或其他英国城市的航班",
                category: .transportation,
                priority: .critical,
                estimatedDays: 45,
                guideContent: "中英航线选择丰富，伦敦希思罗机场是主要入境点。",
                referenceLinks: [],
                tips: ["希思罗机场交通便利", "考虑转机航班节省费用", "注意行李限制"]
            ),
            TaskTemplate(
                title: "购买旅游保险",
                description: "购买适合英国的旅游保险",
                category: .insurance,
                priority: .important,
                estimatedDays: 7,
                guideContent: "虽然英国有NHS，但游客建议购买旅游保险。",
                referenceLinks: [],
                tips: ["包含医疗和意外保障", "确认保险条款", "保留保险单据"]
            ),
            TaskTemplate(
                title: "准备英镑现金",
                description: "兑换英镑现金或准备银行卡",
                category: .finance,
                priority: .recommended,
                estimatedDays: 3,
                guideContent: "英国广泛使用非接触式支付，但仍建议携带少量现金。",
                referenceLinks: [],
                tips: ["银行卡使用便利", "准备少量现金", "了解小费文化"]
            )
        ]
        
        return TripTemplate(
            destination: "英国",
            countryCode: "GB",
            tripTypes: [.freeTravel, .familyTravel, .businessTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "英国旅游准备指南，包含签证和实用旅行建议"
        )
    }
    
    // MARK: - 其他国家模板（简化版）
    
    static func createFranceTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "法国", countryCode: "FR", description: "法国旅游准备指南，包含申根签证和巴黎旅行建议")
    }
    
    static func createItalyTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "意大利", countryCode: "IT", description: "意大利旅游准备指南，包含申根签证和文艺复兴之旅")
    }
    
    static func createGermanyTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "德国", countryCode: "DE", description: "德国旅游准备指南，包含申根签证和德式文化体验")
    }
    
    static func createSpainTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "西班牙", countryCode: "ES", description: "西班牙旅游准备指南，包含申根签证和伊比利亚风情")
    }
    
    static func createNetherlandsTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "荷兰", countryCode: "NL", description: "荷兰旅游准备指南，包含申根签证和郁金香之国")
    }
    
    static func createSwitzerlandTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "瑞士", countryCode: "CH", description: "瑞士旅游准备指南，包含申根签证和阿尔卑斯山之旅")
    }
    
    static func createNorwayTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "挪威", countryCode: "NO", description: "挪威旅游准备指南，包含申根签证和峡湾风光")
    }
    
    static func createSwedenTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "瑞典", countryCode: "SE", description: "瑞典旅游准备指南，包含申根签证和北欧风情")
    }
    
    static func createDenmarkTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "丹麦", countryCode: "DK", description: "丹麦旅游准备指南，包含申根签证和童话王国")
    }
    
    static func createFinlandTemplate() -> TripTemplate {
        return createEuropeTemplate(destination: "芬兰", countryCode: "FI", description: "芬兰旅游准备指南，包含申根签证和极光之旅")
    }
    
    static func createSingaporeTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "确认免签政策",
                description: "中国公民可免签入境新加坡30天",
                category: .visa,
                priority: .important,
                estimatedDays: 1,
                guideContent: "持有效护照可免签停留30天，需要返程机票。",
                tips: ["护照有效期需6个月以上", "准备返程机票", "可能需要酒店预订单"]
            ),
            TaskTemplate(
                title: "预订机票和住宿",
                description: "选择合适的航班和酒店",
                category: .transportation,
                priority: .critical,
                estimatedDays: 20,
                guideContent: "新加坡樟宜机场是重要的航空枢纽，住宿选择丰富。",
                tips: ["樟宜机场设施完善", "市区交通便利", "酒店标准较高"]
            )
        ]
        
        return TripTemplate(
            destination: "新加坡",
            countryCode: "SG",
            tripTypes: [.freeTravel, .familyTravel, .businessTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "新加坡旅游准备指南，免签便利的花园城市"
        )
    }
    
    static func createAustraliaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请澳大利亚签证",
                description: "在线申请澳大利亚旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 14,
                guideContent: "澳大利亚实行电子签证，可在线申请。",
                tips: ["准备英文材料", "提供财力证明", "如实填写申请表"]
            )
        ]
        
        return TripTemplate(
            destination: "澳大利亚",
            countryCode: "AU",
            tripTypes: [.freeTravel, .familyTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "澳大利亚旅游准备指南，南半球的自然奇观"
        )
    }
    
    static func createCanadaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请加拿大签证或eTA",
                description: "根据护照类型申请相应的入境许可",
                category: .visa,
                priority: .critical,
                estimatedDays: 21,
                guideContent: "中国大陆护照需要签证，香港护照可申请eTA。",
                tips: ["提前申请", "准备完整材料", "如实回答问题"]
            )
        ]
        
        return TripTemplate(
            destination: "加拿大",
            countryCode: "CA",
            tripTypes: [.freeTravel, .familyTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "加拿大旅游准备指南，枫叶之国的自然美景"
        )
    }
    
    static func createMalaysiaTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "确认免签政策",
                description: "中国公民可免签入境马来西亚30天",
                category: .visa,
                priority: .important,
                estimatedDays: 1,
                guideContent: "持有效护照可免签停留30天。",
                tips: ["护照有效期需6个月以上", "准备返程机票"]
            )
        ]
        
        return TripTemplate(
            destination: "马来西亚",
            countryCode: "MY",
            tripTypes: [.freeTravel, .familyTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "马来西亚旅游准备指南，多元文化的东南亚国家"
        )
    }
    
    static func createNewZealandTemplate() -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请新西兰签证",
                description: "在线申请新西兰旅游签证",
                category: .visa,
                priority: .critical,
                estimatedDays: 14,
                guideContent: "新西兰实行电子签证系统。",
                tips: ["准备英文材料", "提供行程计划"]
            )
        ]
        
        return TripTemplate(
            destination: "新西兰",
            countryCode: "NZ",
            tripTypes: [.freeTravel, .familyTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: "新西兰旅游准备指南，中土世界的自然奇迹"
        )
    }
    
    // MARK: - 通用欧洲模板
    private static func createEuropeTemplate(destination: String, countryCode: String, description: String) -> TripTemplate {
        let tasks = [
            TaskTemplate(
                title: "申请申根签证",
                description: "准备申根签证申请材料并递交",
                category: .visa,
                priority: .critical,
                estimatedDays: 21,
                guideContent: "申根签证允许在申根区域内自由旅行，需要提供详细行程和财力证明。",
                tips: ["选择停留时间最长的国家申请", "准备英文或当地语言材料", "提供真实完整的行程单"]
            ),
            TaskTemplate(
                title: "预订机票",
                description: "选择合适的航班前往欧洲",
                category: .transportation,
                priority: .critical,
                estimatedDays: 45,
                guideContent: "欧洲航线选择丰富，可考虑直飞或转机航班。",
                tips: ["提前预订节省费用", "注意行李限制", "考虑开口航班"]
            ),
            TaskTemplate(
                title: "购买旅游保险",
                description: "购买符合申根要求的旅游保险",
                category: .insurance,
                priority: .critical,
                estimatedDays: 7,
                guideContent: "申根签证要求购买保额不低于3万欧元的医疗保险。",
                tips: ["确认保险符合申根要求", "保障期覆盖整个行程", "保留保险单据"]
            ),
            TaskTemplate(
                title: "准备欧元现金",
                description: "兑换欧元现金或准备银行卡",
                category: .finance,
                priority: .recommended,
                estimatedDays: 3,
                guideContent: "欧洲广泛使用银行卡，但建议携带适量现金。",
                tips: ["银行卡使用便利", "准备小额现金", "了解当地小费习惯"]
            )
        ]
        
        return TripTemplate(
            destination: destination,
            countryCode: countryCode,
            tripTypes: [.freeTravel, .familyTravel, .businessTravel],
            departureNationalities: [.chinaMainland, .chinaHongKong],
            taskTemplates: tasks,
            description: description
        )
    }
}