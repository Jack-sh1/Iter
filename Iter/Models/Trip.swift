//
//  Trip.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import Foundation

struct Trip: Identifiable, Codable {
    let id = UUID()
    var destination: String
    var departureDate: Date
    var returnDate: Date
    var createdAt: Date
    var tasks: [Task]
    var isCompleted: Bool = false
    
    init(destination: String, departureDate: Date, returnDate: Date) {
        self.destination = destination
        self.departureDate = departureDate
        self.returnDate = returnDate
        self.createdAt = Date()
        self.tasks = TaskTemplateGenerator.generateTasks(for: destination)
    }
    
    // 计算行程天数
    var duration: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: departureDate, to: returnDate)
        return (components.day ?? 0) + 1
    }
    
    // 格式化日期显示
    var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return "\(formatter.string(from: departureDate)) - \(formatter.string(from: returnDate))"
    }
    
    // 距离出发还有多少天
    var daysUntilDeparture: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: departureDate)
        return components.day ?? 0
    }
    
    // 添加任务到行程中
    mutating func addTask(_ task: Task) {
        tasks.append(task)
    }
    
    // 移除任务
    mutating func removeTask(at index: Int) {
        guard index >= 0 && index < tasks.count else { return }
        tasks.remove(at: index)
    }
    
    // 更新任务状态
    mutating func updateTask(at index: Int, with updatedTask: Task) {
        guard index >= 0 && index < tasks.count else { return }
        tasks[index] = updatedTask
    }
}