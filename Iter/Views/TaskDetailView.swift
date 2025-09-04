//
//  TaskDetailView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct TaskDetailView: View {
    let task: Task
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var tripStore: TripStore
    @State private var isCompleted: Bool
    
    init(task: Task, trip: Trip) {
        self.task = task
        self.trip = trip
        self._isCompleted = State(initialValue: task.isCompleted)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 任务头部信息
                    TaskHeaderSection(task: task, trip: trip, isCompleted: $isCompleted, onStatusChange: updateTaskStatus)
                    
                    // 主要内容区域
                    VStack(spacing: 20) {
                        // 是什么 (What) 部分
                        if !task.whatSection.isEmpty {
                            ContentSection(
                                title: "是什么",
                                icon: "info.circle",
                                content: task.whatSection,
                                color: .blue
                            )
                        }
                        
                        // 怎么做 (How) 部分
                        if !task.howSection.isEmpty {
                            ContentSection(
                                title: "怎么做",
                                icon: "list.bullet",
                                content: task.howSection,
                                color: .green
                            )
                        }
                        
                        // 行动点 (Action) 部分
                        if !task.quickLinks.isEmpty {
                            ActionSection(quickLinks: task.quickLinks)
                        }
                        
                        // 任务提醒和建议
                        TaskTipsSection(task: task, trip: trip)
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 20)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isCompleted ? "标记未完成" : "标记完成") {
                        isCompleted.toggle()
                        updateTaskStatus()
                    }
                    .foregroundColor(isCompleted ? .orange : .green)
                }
            }
        }
    }
    
    private func updateTaskStatus() {
        // 找到对应的行程索引
        if let tripIndex = tripStore.trips.firstIndex(where: { $0.id == trip.id }) {
            // 找到对应的任务索引
            if let taskIndex = tripStore.trips[tripIndex].tasks.firstIndex(where: { $0.id == task.id }) {
                // 更新任务状态
                tripStore.trips[tripIndex].tasks[taskIndex].isCompleted = isCompleted
                // 保存到本地存储
                tripStore.saveTrips()
            }
        }
    }
}

struct TaskHeaderSection: View {
    let task: Task
    let trip: Trip
    @Binding var isCompleted: Bool
    let onStatusChange: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // 任务完成状态指示器
            HStack {
                Button(action: {
                    isCompleted.toggle()
                    onStatusChange()
                }) {
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title)
                        .foregroundColor(isCompleted ? .green : .gray)
                }
                
                Spacer()
                
                // 优先级和时间节点
                VStack(alignment: .trailing, spacing: 4) {
                    Text(task.timeNode.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if task.priority != .medium {
                        Text(task.priority.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(priorityColor(task.priority))
                            .clipShape(Capsule())
                    }
                }
            }
            
            // 任务标题
            Text(task.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .strikethrough(isCompleted)
            
            // 任务描述
            if !task.description.isEmpty {
                Text(task.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // 任务状态和时间信息
            HStack(spacing: 20) {
                if let duration = task.estimatedDuration {
                    VStack(spacing: 4) {
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                        Text(duration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                VStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .foregroundColor(.orange)
                    Text("\(trip.daysUntilDeparture)天后出发")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                let urgency = task.urgencyLevel(departureDate: trip.departureDate)
                if urgency != "正常" {
                    VStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(urgency == "紧急" ? .red : .orange)
                        Text(urgency)
                            .font(.caption)
                            .foregroundColor(urgency == "紧急" ? .red : .orange)
                    }
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .high:
            return .red
        case .medium:
            return .orange
        case .low:
            return .gray
        }
    }
}

struct ContentSection: View {
    let title: String
    let icon: String
    let content: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 部分标题
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.headline)
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // 内容文本
            Text(content)
                .font(.body)
                .foregroundColor(.primary)
                .lineSpacing(4)
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct ActionSection: View {
    let quickLinks: [QuickLink]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 部分标题
            HStack(spacing: 8) {
                Image(systemName: "link")
                    .foregroundColor(.purple)
                    .font(.headline)
                
                Text("行动点")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // 快捷链接按钮
            VStack(spacing: 12) {
                ForEach(quickLinks) { link in
                    QuickLinkButton(link: link)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct QuickLinkButton: View {
    let link: QuickLink
    
    var body: some View {
        Button(action: {
            if let url = URL(string: link.url) {
                UIApplication.shared.open(url)
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: "safari")
                    .foregroundColor(.blue)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(link.title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    if let description = link.description {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                Image(systemName: "arrow.up.right")
                    .foregroundColor(.blue)
                    .font(.caption)
            }
            .padding(12)
            .background(Color.blue.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TaskTipsSection: View {
    let task: Task
    let trip: Trip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb")
                    .foregroundColor(.yellow)
                    .font(.headline)
                
                Text("温馨提示")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                // 基于任务类型的提示
                if task.title.contains("签证") {
                    TipItem(
                        icon: "clock",
                        text: "签证办理通常需要5-15个工作日，建议提前申请",
                        color: .orange
                    )
                    TipItem(
                        icon: "doc.text",
                        text: "准备材料时请仔细核对要求，避免因材料不全被拒签",
                        color: .blue
                    )
                } else if task.title.contains("机票") {
                    TipItem(
                        icon: "airplane",
                        text: "提前预订机票可以获得更优惠的价格",
                        color: .green
                    )
                    TipItem(
                        icon: "calendar",
                        text: "注意查看航班时间，避免红眼航班影响行程",
                        color: .blue
                    )
                } else if task.title.contains("保险") {
                    TipItem(
                        icon: "shield",
                        text: "选择保险时注意保障范围，特别是医疗和意外保障",
                        color: .green
                    )
                }
                
                // 通用时间提醒
                let urgency = task.urgencyLevel(departureDate: trip.departureDate)
                if urgency == "紧急" {
                    TipItem(
                        icon: "exclamationmark.triangle.fill",
                        text: "此任务已进入紧急状态，请尽快处理",
                        color: .red
                    )
                } else if urgency == "即将到期" {
                    TipItem(
                        icon: "clock.fill",
                        text: "此任务即将到期，建议优先处理",
                        color: .orange
                    )
                }
            }
        }
        .padding(16)
        .background(Color.yellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
        )
    }
}

struct TipItem: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.caption)
                .frame(width: 16)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
                .lineLimit(nil)
            
            Spacer()
        }
    }
}

#Preview {
    let sampleTask = Task(
        title: "办理日本签证",
        description: "申请日本旅游签证",
        timeNode: .threeMonthsBefore,
        priority: .high,
        whatSection: "日本签证是前往日本旅游的必要证件，通常需要提前1-2个月申请。",
        howSection: "1. 准备护照、照片、申请表\n2. 提供在职证明和财力证明\n3. 前往领事馆或委托代办机构\n4. 等待审核结果（通常5-10个工作日）",
        quickLinks: [
            QuickLink(title: "日本领事馆官网", url: "https://www.cn.emb-japan.go.jp/"),
            QuickLink(title: "签证代办机构", url: "https://www.ctrip.com/")
        ],
        estimatedDuration: "1-2周"
    )
    
    let sampleTrip = Trip(
        destination: "东京, 日本",
        departureDate: Date().addingTimeInterval(60 * 24 * 60 * 60),
        returnDate: Date().addingTimeInterval(67 * 24 * 60 * 60)
    )
    
    TaskDetailView(task: sampleTask, trip: sampleTrip)
        .environmentObject(TripStore())
}