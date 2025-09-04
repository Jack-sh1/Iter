//
//  HomeView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var tripStore: TripStore
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景渐变
                LinearGradient(
                    gradient: Gradient(colors: [Color(.systemBackground), Color.blue.opacity(0.02)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 主要内容区域
                    if tripStore.trips.isEmpty {
                        EmptyStateView()
                    } else {
                        TripListView(tripStore: tripStore)
                    }
                }
                

            }
            .navigationTitle("我的行程")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // 图标和装饰
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "airplane.departure")
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(.blue)
            }
            
            VStack(spacing: 12) {
                Text("开始你的旅行规划")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("创建你的第一个行程\n让每次旅行都充满期待")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            
            Spacer()
            
            // 提示文字
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.down")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text("点击下方按钮开始创建")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .clipShape(Capsule())
            }
            .padding(.bottom, 20)
        }
        .padding(.horizontal, 40)
    }
}

struct TripListView: View {
    @ObservedObject var tripStore: TripStore
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // 即将到来的行程
                if !tripStore.upcomingTrips.isEmpty {
                    SectionHeaderView(title: "即将到来")
                    ForEach(tripStore.upcomingTrips) { trip in
                        TripCardView(trip: trip, tripStore: tripStore)
                    }
                }
                
                // 过去的行程
                if !tripStore.pastTrips.isEmpty {
                    SectionHeaderView(title: "过去的行程")
                    ForEach(tripStore.pastTrips) { trip in
                        TripCardView(trip: trip, tripStore: tripStore, isPast: true)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
}

struct SectionHeaderView: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.top, 8)
    }
}

struct TripCardView: View {
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    var isPast: Bool = false
    @State private var showTripAxis = false
    
    var completedTasksCount: Int {
        trip.tasks.filter { $0.isCompleted }.count
    }
    
    var totalTasksCount: Int {
        trip.tasks.count
    }
    
    var progressValue: Double {
        guard totalTasksCount > 0 else { return 0.0 }
        return Double(completedTasksCount) / Double(totalTasksCount)
    }
    
    var body: some View {
        Button(action: {
            showTripAxis = true
        }) {
            VStack(spacing: 0) {
                // 主要信息区域
                VStack(alignment: .leading, spacing: 16) {
                    // 目的地和状态
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(trip.destination)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(trip.dateRangeString)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        // 右侧状态信息
                        VStack(alignment: .trailing, spacing: 6) {
                            if !isPast {
                                if trip.daysUntilDeparture > 0 {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(trip.daysUntilDeparture)")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.blue)
                                        Text("天后出发")
                                            .font(.caption2)
                                            .foregroundColor(.blue)
                                    }
                                } else if trip.daysUntilDeparture == 0 {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("今天")
                                            .font(.headline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.green)
                                        Text("出发")
                                            .font(.caption2)
                                            .foregroundColor(.green)
                                    }
                                } else {
                                    Text("进行中")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.orange)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.orange.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            } else {
                                Text("已完成")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                            
                            Text("\(trip.duration)天")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // 进度条区域
                    if !isPast {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                    Text("准备进度")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("\(completedTasksCount)/\(totalTasksCount)")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                            }
                            
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 4)
                                        .clipShape(Capsule())
                                    
                                    Rectangle()
                                        .fill(LinearGradient(
                                            gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                        .frame(width: geometry.size.width * progressValue, height: 4)
                                        .clipShape(Capsule())
                                        .animation(.easeInOut(duration: 0.5), value: progressValue)
                                }
                            }
                            .frame(height: 4)
                        }
                    }
                }
                .padding(20)
                .background(Color(.systemBackground))
                
                // 底部操作区域
                HStack {
                    Text("查看详情")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.blue.opacity(0.05))
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
            .opacity(isPast ? 0.8 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button("删除", role: .destructive) {
                tripStore.deleteTrip(trip)
            }
        }
        .sheet(isPresented: $showTripAxis) {
            TripAxisView(tripStore: tripStore, trip: trip)
                .environmentObject(tripStore)
        }
    }
}

#Preview {
    HomeView(tripStore: TripStore())
}