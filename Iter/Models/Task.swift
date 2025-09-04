//
//  Task.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation

// 时间节点枚举
enum TimeNode: String, CaseIterable, Codable {
    case threeMonthsBefore = "出发前2-3个月"
    case oneMonthBefore = "出发前1个月"
    case oneWeekBefore = "出发前1周"
    case departureDay = "出发当天"
    
    // 获取相对于出发日期的天数
    func daysBeforeDeparture() -> Int {
        switch self {
        case .threeMonthsBefore:
            return 90
        case .oneMonthBefore:
            return 30
        case .oneWeekBefore:
            return 7
        case .departureDay:
            return 0
        }
    }
}

// 任务优先级
enum TaskPriority: String, CaseIterable, Codable {
    case high = "重要"
    case medium = "一般"
    case low = "可选"
    
    var color: String {
        switch self {
        case .high:
            return "red"
        case .medium:
            return "orange"
        case .low:
            return "gray"
        }
    }
}

// 快捷链接
struct QuickLink: Identifiable, Codable {
    let id = UUID()
    let title: String
    let url: String
    let description: String?
    
    init(title: String, url: String, description: String? = nil) {
        self.title = title
        self.url = url
        self.description = description
    }
}

// 任务模型
struct Task: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var timeNode: TimeNode
    var priority: TaskPriority
    var isCompleted: Bool
    var whatSection: String // 是什么
    var howSection: String // 怎么做
    var quickLinks: [QuickLink] // 行动点
    var estimatedDuration: String? // 预计耗时
    var createdAt: Date
    
    init(title: String, 
         description: String, 
         timeNode: TimeNode, 
         priority: TaskPriority = .medium,
         whatSection: String = "",
         howSection: String = "",
         quickLinks: [QuickLink] = [],
         estimatedDuration: String? = nil) {
        self.title = title
        self.description = description
        self.timeNode = timeNode
        self.priority = priority
        self.isCompleted = false
        self.whatSection = whatSection
        self.howSection = howSection
        self.quickLinks = quickLinks
        self.estimatedDuration = estimatedDuration
        self.createdAt = Date()
    }
    
    // 检查任务是否应该显示（基于当前日期和出发日期）
    func shouldShow(departureDate: Date) -> Bool {
        let calendar = Calendar.current
        let daysUntilDeparture = calendar.dateComponents([.day], from: Date(), to: departureDate).day ?? 0
        return daysUntilDeparture <= timeNode.daysBeforeDeparture()
    }
    
    // 获取任务的紧急程度
    func urgencyLevel(departureDate: Date) -> String {
        let calendar = Calendar.current
        let daysUntilDeparture = calendar.dateComponents([.day], from: Date(), to: departureDate).day ?? 0
        let taskDeadline = timeNode.daysBeforeDeparture()
        
        if daysUntilDeparture <= taskDeadline {
            if daysUntilDeparture <= taskDeadline / 2 {
                return "紧急"
            } else {
                return "即将到期"
            }
        }
        return "正常"
    }
}

// 任务模板生成器
struct TaskTemplateGenerator {
    static func generateTasks(for destination: String) -> [Task] {
        var tasks: [Task] = []
        
        // 基础任务（适用于所有目的地）
        tasks.append(contentsOf: getBasicTasks())
        
        // 根据目的地添加特定任务
        if destination.contains("日本") || destination.contains("Japan") || destination.contains("东京") || destination.contains("大阪") {
            tasks.append(contentsOf: getJapanTasks())
        } else if destination.contains("英国") || destination.contains("UK") || destination.contains("Britain") ||
                  destination.contains("伦敦") || destination.contains("London") {
            tasks.append(contentsOf: getUKTasks())
        } else if destination.contains("欧洲") || destination.contains("Europe") || 
                  destination.contains("法国") || destination.contains("德国") || 
                  destination.contains("意大利") || destination.contains("西班牙") ||
                  destination.contains("巴黎") || destination.contains("罗马") || destination.contains("柏林") {
            tasks.append(contentsOf: getEuropeTasks())
        } else if destination.contains("美国") || destination.contains("USA") || destination.contains("America") ||
                  destination.contains("纽约") || destination.contains("洛杉矶") {
            tasks.append(contentsOf: getUSATasks())
        } else if destination.contains("泰国") || destination.contains("Thailand") || destination.contains("曼谷") {
            tasks.append(contentsOf: getThailandTasks())
        } else if destination.contains("韩国") || destination.contains("Korea") || destination.contains("首尔") {
            tasks.append(contentsOf: getKoreaTasks())
        }
        
        return tasks
    }
    
    private static func getBasicTasks() -> [Task] {
        return [
            Task(
                title: "预订国际机票",
                description: "选择合适的航班时间和价格",
                timeNode: .threeMonthsBefore,
                priority: .high,
                whatSection: "国际机票是出行的基础，提前预订可以获得更优惠的价格。建议提前2-3个月开始关注价格走势。",
                howSection: "1. 比较不同航空公司的价格和服务\n2. 选择合适的出发和返程时间\n3. 确认护照有效期（至少6个月）\n4. 考虑是否需要中转\n5. 完成在线预订和支付\n6. 保存电子票据",
                quickLinks: [
                    QuickLink(title: "携程机票", url: "https://flights.ctrip.com", description: "国内知名机票预订平台"),
                    QuickLink(title: "去哪儿网", url: "https://flight.qunar.com", description: "比价搜索引擎"),
                    QuickLink(title: "天巡网", url: "https://www.skyscanner.com.cn", description: "全球机票比价")
                ],
                estimatedDuration: "1-2小时"
            ),
            Task(
                title: "预订住宿",
                description: "选择合适的酒店或民宿",
                timeNode: .oneMonthBefore,
                priority: .high,
                whatSection: "住宿是旅行的重要组成部分，好的住宿可以大大提升旅行体验。",
                howSection: "1. 确定住宿区域和预算\n2. 比较酒店、民宿等不同类型\n3. 查看评价和设施\n4. 确认取消政策\n5. 完成预订并保存确认单",
                quickLinks: [
                    QuickLink(title: "Booking.com", url: "https://www.booking.com", description: "全球酒店预订平台"),
                    QuickLink(title: "Airbnb", url: "https://www.airbnb.cn", description: "民宿预订平台"),
                    QuickLink(title: "携程酒店", url: "https://hotels.ctrip.com", description: "国内酒店预订")
                ],
                estimatedDuration: "1-2小时"
            ),
            Task(
                title: "购买旅游保险",
                description: "为旅行提供医疗和意外保障",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "旅游保险为您的旅行提供医疗、意外、行李丢失等多重保障，是出境旅行的重要保护。",
                howSection: "1. 评估保险需求（医疗、意外、行李、航班延误等）\n2. 比较不同保险公司的产品和价格\n3. 选择适合的保障额度和期限\n4. 在线购买并保存保单\n5. 记录保险公司联系方式",
                quickLinks: [
                    QuickLink(title: "平安保险", url: "https://www.pingan.com", description: "境外旅游保险"),
                    QuickLink(title: "中国人保", url: "https://www.picc.com", description: "旅游意外险"),
                    QuickLink(title: "安联保险", url: "https://www.allianz.com.cn", description: "全球旅行保险")
                ],
                estimatedDuration: "30分钟"
            ),
            Task(
                title: "规划详细行程",
                description: "制定每日行程安排",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "详细的行程规划可以帮助您充分利用旅行时间，不错过重要景点。",
                howSection: "1. 列出必去景点和活动\n2. 安排每日行程路线\n3. 预订热门景点门票\n4. 规划交通方式\n5. 准备备选方案",
                quickLinks: [
                    QuickLink(title: "马蜂窝", url: "https://www.mafengwo.cn", description: "旅游攻略和游记"),
                    QuickLink(title: "穷游网", url: "https://www.qyer.com", description: "自助游攻略"),
                    QuickLink(title: "TripAdvisor", url: "https://www.tripadvisor.cn", description: "景点评价和推荐")
                ],
                estimatedDuration: "2-3小时"
            ),
            Task(
                title: "兑换外币",
                description: "准备当地货币",
                timeNode: .oneWeekBefore,
                priority: .medium,
                whatSection: "虽然现在移动支付很普及，但准备一些当地现金仍然很有必要。",
                howSection: "1. 了解当地货币和汇率\n2. 选择银行或兑换点\n3. 预约兑换服务\n4. 准备小面额现金\n5. 了解当地支付习惯",
                quickLinks: [
                    QuickLink(title: "中国银行", url: "https://www.boc.cn", description: "外币兑换服务"),
                    QuickLink(title: "工商银行", url: "https://www.icbc.com.cn", description: "外汇业务"),
                    QuickLink(title: "汇率查询", url: "https://www.xe.com", description: "实时汇率")
                ],
                estimatedDuration: "30分钟"
            ),
            Task(
                title: "准备行李",
                description: "整理和打包行李",
                timeNode: .departureDay,
                priority: .low,
                whatSection: "合理的行李准备可以让您的旅行更加舒适便利。",
                howSection: "1. 制作行李清单\n2. 检查天气预报选择衣物\n3. 准备必需品和药品\n4. 确认行李重量限制\n5. 准备随身携带物品",
                quickLinks: [
                    QuickLink(title: "行李清单模板", url: "https://example.com/checklist", description: "旅行打包清单"),
                    QuickLink(title: "天气预报", url: "https://weather.com", description: "目的地天气")
                ],
                estimatedDuration: "1-2小时"
            )
        ]
    }
    
    private static func getJapanTasks() -> [Task] {
        return [
            Task(
                title: "办理日本签证",
                description: "申请日本旅游签证",
                timeNode: .threeMonthsBefore,
                priority: .high,
                whatSection: "日本签证是前往日本旅游的必要证件，通常需要提前1-2个月申请。日本对中国游客实行签证政策，需要通过指定旅行社代办。",
                howSection: "1. 选择有资质的旅行社或代办机构\n2. 准备护照、照片、申请表\n3. 提供在职证明和财力证明\n4. 提交行程计划和酒店预订\n5. 等待审核结果（通常5-10个工作日）\n6. 领取签证并核对信息",
                quickLinks: [
                    QuickLink(title: "日本领事馆官网", url: "https://www.cn.emb-japan.go.jp/", description: "官方签证信息"),
                    QuickLink(title: "携程签证", url: "https://visa.ctrip.com", description: "签证代办服务")
                ],
                estimatedDuration: "1-2周"
            ),
            Task(
                title: "购买JR Pass",
                description: "预订日本铁路通票",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "JR Pass是外国游客专享的日本铁路通票，可以无限次乘坐JR线路，非常适合多城市旅行。",
                howSection: "1. 选择合适的通票类型（7日、14日、21日）\n2. 在线购买兑换券\n3. 到达日本后在指定地点兑换\n4. 了解使用规则和限制",
                quickLinks: [
                    QuickLink(title: "JR Pass官网", url: "https://www.jrpass.com", description: "官方购买渠道"),
                    QuickLink(title: "携程JR Pass", url: "https://trains.ctrip.com", description: "中文购买服务")
                ],
                estimatedDuration: "30分钟"
            ),
            Task(
                title: "下载日本旅行App",
                description: "安装实用的日本旅行应用",
                timeNode: .oneWeekBefore,
                priority: .low,
                whatSection: "一些专门的日本旅行App可以大大提升您的旅行体验。",
                howSection: "1. 下载Google翻译（离线翻译）\n2. 安装换乘案内（交通查询）\n3. 下载Tabelog（美食推荐）\n4. 安装PayPay或其他支付App",
                quickLinks: [
                    QuickLink(title: "App Store", url: "https://apps.apple.com", description: "iOS应用下载"),
                    QuickLink(title: "Google Play", url: "https://play.google.com", description: "Android应用下载")
                ],
                estimatedDuration: "20分钟"
            )
        ]
    }
    
    private static func getUKTasks() -> [Task] {
        return [
            Task(
                title: "办理英国签证",
                description: "申请英国旅游签证",
                timeNode: .threeMonthsBefore,
                priority: .high,
                whatSection: "英国签证是前往英国旅游的必要证件。英国已脱离欧盟，需要单独申请英国签证，不能使用申根签证。",
                howSection: "1. 在线填写签证申请表\n2. 准备护照、照片、财力证明\n3. 提供行程计划和住宿预订\n4. 预约签证中心递交材料\n5. 缴费并录入生物识别信息\n6. 等待审核结果（通常15个工作日）\n7. 领取签证",
                quickLinks: [
                    QuickLink(title: "英国政府官网", url: "https://www.gov.uk/apply-uk-visa", description: "官方签证申请指南"),
                    QuickLink(title: "VFS Global", url: "https://www.vfsglobal.co.uk", description: "英国签证申请中心")
                ],
                estimatedDuration: "2-3周"
            ),
            Task(
                title: "购买伦敦交通卡",
                description: "预订Oyster Card或Travelcard",
                timeNode: .oneWeekBefore,
                priority: .medium,
                whatSection: "伦敦交通卡可以让您方便地使用地铁、公交和部分火车服务，比单次购票更经济。",
                howSection: "1. 选择Oyster Card或Travelcard\n2. 确定使用区域和天数\n3. 可以在线预订或到达后购买\n4. 了解使用方法和充值方式",
                quickLinks: [
                    QuickLink(title: "TfL官网", url: "https://tfl.gov.uk", description: "伦敦交通官方网站"),
                    QuickLink(title: "Oyster Card", url: "https://oyster.tfl.gov.uk", description: "交通卡购买")
                ],
                estimatedDuration: "30分钟"
            )
        ]
    }
    
    private static func getEuropeTasks() -> [Task] {
        return [
            Task(
                title: "办理申根签证",
                description: "申请欧洲申根区签证",
                timeNode: .threeMonthsBefore,
                priority: .high,
                whatSection: "申根签证允许您在26个欧洲国家自由旅行，是欧洲旅游的必备证件。需要向主要目的地国家申请。",
                howSection: "1. 确定主要目的地国家（停留时间最长）\n2. 准备签证材料（护照、照片、行程单、酒店预订等）\n3. 在线预约签证中心\n4. 递交材料并缴费\n5. 等待审核结果（通常15个工作日）\n6. 领取签证",
                quickLinks: [
                    QuickLink(title: "VFS Global", url: "https://www.vfsglobal.com", description: "签证申请中心"),
                    QuickLink(title: "欧洲签证信息", url: "https://europa.eu/", description: "官方签证指南")
                ],
                estimatedDuration: "2-3周"
            ),
            Task(
                title: "购买欧铁通票",
                description: "预订欧洲铁路通票",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "欧铁通票让您可以灵活地在欧洲各国间旅行，适合多国游。",
                howSection: "1. 选择通票类型（连续或弹性）\n2. 确定有效期和覆盖国家\n3. 在线购买并打印\n4. 了解预订座位的要求",
                quickLinks: [
                    QuickLink(title: "Eurail官网", url: "https://www.eurail.com", description: "欧铁通票官方网站"),
                    QuickLink(title: "携程欧铁", url: "https://trains.ctrip.com", description: "中文购买服务")
                ],
                estimatedDuration: "45分钟"
            )
        ]
    }
    
    private static func getUSATasks() -> [Task] {
        return [
            Task(
                title: "申请美国签证",
                description: "申请美国B1/B2旅游签证",
                timeNode: .threeMonthsBefore,
                priority: .high,
                whatSection: "美国B1/B2签证是前往美国旅游、商务的必要证件，需要面试。",
                howSection: "1. 在线填写DS-160表格\n2. 缴纳签证费（约160美元）\n3. 预约面试时间\n4. 准备面试材料和问题\n5. 参加领事馆面试\n6. 等待签证结果",
                quickLinks: [
                    QuickLink(title: "美国签证官网", url: "https://travel.state.gov", description: "官方签证信息"),
                    QuickLink(title: "CGI预约系统", url: "https://www.ustraveldocs.com", description: "面试预约平台")
                ],
                estimatedDuration: "2-4周"
            ),
            Task(
                title: "申请ESTA授权",
                description: "申请电子旅行授权（如适用）",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "如果您持有免签国家护照，可以申请ESTA代替签证。",
                howSection: "1. 访问ESTA官方网站\n2. 填写申请表格\n3. 支付申请费用\n4. 等待审核结果（通常几分钟到72小时）",
                quickLinks: [
                    QuickLink(title: "ESTA官网", url: "https://esta.cbp.dhs.gov", description: "官方ESTA申请")
                ],
                estimatedDuration: "30分钟"
            )
        ]
    }
    
    private static func getThailandTasks() -> [Task] {
        return [
            Task(
                title: "办理泰国签证",
                description: "申请泰国旅游签证或落地签",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "中国公民可以申请泰国旅游签证或选择落地签，建议提前办理以避免排队。",
                howSection: "1. 选择提前签证或落地签\n2. 准备护照、照片、申请表\n3. 提供往返机票和酒店预订\n4. 前往领事馆或在机场办理\n5. 缴费并等待审核",
                quickLinks: [
                    QuickLink(title: "泰国领事馆", url: "https://www.thaiembassy.org", description: "官方签证信息"),
                    QuickLink(title: "携程签证", url: "https://visa.ctrip.com", description: "签证代办")
                ],
                estimatedDuration: "3-5天"
            )
        ]
    }
    
    private static func getKoreaTasks() -> [Task] {
        return [
            Task(
                title: "办理韩国签证",
                description: "申请韩国旅游签证",
                timeNode: .oneMonthBefore,
                priority: .medium,
                whatSection: "中国公民前往韩国需要签证，可以申请单次或多次入境签证。",
                howSection: "1. 准备签证申请材料\n2. 填写申请表格\n3. 预约签证中心\n4. 递交材料并缴费\n5. 等待审核结果（通常5-7个工作日）",
                quickLinks: [
                    QuickLink(title: "韩国领事馆", url: "https://chn.mofa.go.kr", description: "官方签证信息"),
                    QuickLink(title: "韩国签证中心", url: "https://www.vfsglobal.cn", description: "签证申请中心")
                ],
                estimatedDuration: "1周"
            )
        ]
    }
}