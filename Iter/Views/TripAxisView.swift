//
//  TripAxisView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct TripAxisView: View {
    @ObservedObject var tripStore: TripStore
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTask: Task?
    @State private var showingTaskDetail = false
    
    // 从tripStore中获取最新的trip数据
    var currentTrip: Trip {
        tripStore.trips.first { $0.id == trip.id } ?? trip
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // 顶部行程信息
                    TripHeaderView(trip: currentTrip)
                    
                    // 时间轴视图
                    TimelineView(trip: currentTrip, selectedTask: $selectedTask, showingTaskDetail: $showingTaskDetail)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("返回") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("编辑行程") {
                            // TODO: 编辑功能
                        }
                        Button("分享行程") {
                            // TODO: 分享功能
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingTaskDetail) {
            if let task = selectedTask {
                TaskDetailView(task: task, trip: currentTrip)
                    .environmentObject(tripStore)
            }
        }
    }
}

struct TripHeaderView: View {
    let trip: Trip
    
    var body: some View {
        VStack(spacing: 16) {
            // 目的地和倒计时
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(trip.destination)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                        
                        if trip.daysUntilDeparture > 0 {
                            Text("距离出发还有 \(trip.daysUntilDeparture) 天")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                        } else if trip.daysUntilDeparture == 0 {
                            Text("今天出发！")
                                .font(.subheadline)
                                .foregroundColor(.green)
                                .fontWeight(.semibold)
                        } else {
                            Text("行程已开始")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                Spacer()
                
                // 行程进度环
                ProgressRingView(trip: trip)
            }
            
            // 行程日期范围
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("出发")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDate(trip.departureDate))
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.gray)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("返程")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDate(trip.returnDate))
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        return formatter.string(from: date)
    }
}

struct ProgressRingView: View {
    let trip: Trip
    
    var completedTasks: Int {
        trip.tasks.filter { $0.isCompleted }.count
    }
    
    var totalTasks: Int {
        trip.tasks.count
    }
    
    var progress: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                .frame(width: 60, height: 60)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: progress)
            
            VStack(spacing: 2) {
                Text("\(completedTasks)")
                    .font(.headline)
                    .fontWeight(.bold)
                Text("/\(totalTasks)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct TimelineView: View {
    let trip: Trip
    @Binding var selectedTask: Task?
    @Binding var showingTaskDetail: Bool
    
    // 按时间节点分组任务
    var groupedTasks: [(TimeNode, [Task])] {
        let grouped = Dictionary(grouping: trip.tasks) { $0.timeNode }
        return TimeNode.allCases.compactMap { timeNode in
            if let tasks = grouped[timeNode], !tasks.isEmpty {
                return (timeNode, tasks.sorted { $0.priority.rawValue < $1.priority.rawValue })
            }
            return nil
        }
    }
    
    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(groupedTasks.enumerated()), id: \.offset) { index, group in
                let (timeNode, tasks) = group
                
                TimelineNodeView(
                    timeNode: timeNode,
                    tasks: tasks,
                    trip: trip,
                    isLast: index == groupedTasks.count - 1,
                    selectedTask: $selectedTask,
                    showingTaskDetail: $showingTaskDetail
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
}

struct TimelineNodeView: View {
    let timeNode: TimeNode
    let tasks: [Task]
    let trip: Trip
    let isLast: Bool
    @Binding var selectedTask: Task?
    @Binding var showingTaskDetail: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 时间节点标题
            HStack {
                // 时间轴圆点
                ZStack {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 16, height: 16)
                    
                    Circle()
                        .fill(Color.themeBackground)
                        .frame(width: 8, height: 8)
                }
                
                Text(timeNode.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                // 显示该节点的完成进度
                let completedCount = tasks.filter { $0.isCompleted }.count
                Text("\(completedCount)/\(tasks.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.2))
                    .clipShape(Capsule())
            }
            .padding(.bottom, 16)
            
            // 任务卡片列表
            VStack(spacing: 12) {
                ForEach(tasks) { task in
                    TaskCardView(
                        task: task,
                        trip: trip,
                        onTap: {
                            selectedTask = task
                            showingTaskDetail = true
                        }
                    )
                }
            }
            .padding(.leading, 24) // 与时间轴对齐
            
            // 时间轴连接线
            if !isLast {
                HStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 2, height: 40)
                        .padding(.leading, 7) // 居中对齐圆点
                    
                    Spacer()
                }
                .padding(.top, 16)
            }
        }
    }
}

struct TaskCardView: View {
    let task: Task
    let trip: Trip
    let onTap: () -> Void
    @EnvironmentObject var tripStore: TripStore
    
    // 从tripStore中获取最新的任务数据
    var currentTask: Task {
        if let tripIndex = tripStore.trips.firstIndex(where: { $0.id == trip.id }),
           let taskIndex = tripStore.trips[tripIndex].tasks.firstIndex(where: { $0.id == task.id }) {
            return tripStore.trips[tripIndex].tasks[taskIndex]
        }
        return task
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // 完成状态复选框
                Button(action: {
                    toggleTaskCompletion()
                }) {
                    Image(systemName: currentTask.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(currentTask.isCompleted ? .green : .gray)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    // 任务标题和优先级
                    HStack {
                        Text(currentTask.title)
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .strikethrough(currentTask.isCompleted)
                        
                        Spacer()
                        
                        // 优先级标签
                        if currentTask.priority != .medium {
                            Text(currentTask.priority.rawValue)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(priorityColor(currentTask.priority))
                                .clipShape(Capsule())
                        }
                    }
                    
                    // 任务描述
                    if !currentTask.description.isEmpty {
                        Text(currentTask.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    // 预计耗时和紧急程度
                    HStack {
                        if let duration = currentTask.estimatedDuration {
                            Label(duration, systemImage: "clock")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        let urgency = currentTask.urgencyLevel(departureDate: trip.departureDate)
                        if urgency != "正常" {
                            Text(urgency)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(urgency == "紧急" ? .red : .orange)
                        }
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(16)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            .opacity(currentTask.isCompleted ? 0.7 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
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
    
    private func toggleTaskCompletion() {
        // 找到对应的行程索引
        if let tripIndex = tripStore.trips.firstIndex(where: { $0.id == trip.id }) {
            // 找到对应的任务索引
            if let taskIndex = tripStore.trips[tripIndex].tasks.firstIndex(where: { $0.id == task.id }) {
                // 切换任务状态
                tripStore.trips[tripIndex].tasks[taskIndex].isCompleted.toggle()
                // 保存到本地存储
                tripStore.saveTrips()
            }
        }
    }
}

#Preview {
    let sampleTrip = Trip(
        destination: "东京, 日本",
        departureDate: Date().addingTimeInterval(60 * 24 * 60 * 60), // 60天后
        returnDate: Date().addingTimeInterval(67 * 24 * 60 * 60) // 67天后
    )
    
    TripAxisView(tripStore: TripStore(), trip: sampleTrip)
}