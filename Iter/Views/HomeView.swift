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
    @State private var animateIcon = false
    @State private var showContent = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // 动画图标组合
            ZStack {
                // 背景装饰圆圈
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.blue.opacity(0.15),
                                Color.blue.opacity(0.05)
                            ]),
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .scaleEffect(animateIcon ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: animateIcon)
                
                // 主图标
                VStack(spacing: 8) {
                    Image(systemName: "airplane.departure")
                        .font(.system(size: 50, weight: .light))
                        .foregroundColor(.blue)
                        .rotationEffect(.degrees(animateIcon ? 5 : -5))
                        .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: animateIcon)
                    
                    // 装饰性小图标
                    HStack(spacing: 12) {
                        Image(systemName: "location.fill")
                            .font(.caption)
                            .foregroundColor(.green.opacity(0.7))
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.pink.opacity(0.7))
                        Image(systemName: "camera.fill")
                            .font(.caption)
                            .foregroundColor(.orange.opacity(0.7))
                    }
                    .opacity(showContent ? 1 : 0)
                    .animation(.easeInOut(duration: 1.0).delay(0.5), value: showContent)
                }
            }
            
            // 文字内容
            VStack(spacing: 16) {
                Text("开始规划你的第一场旅行吧！")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .opacity(showContent ? 1 : 0)
                    .animation(.easeInOut(duration: 1.0).delay(0.3), value: showContent)
                
                VStack(spacing: 8) {
                    Text("✈️ 制定详细的行程计划")
                        .font(.body)
                        .foregroundColor(.secondary)
                    Text("📝 管理旅行任务清单")
                        .font(.body)
                        .foregroundColor(.secondary)
                    Text("🎯 追踪准备进度")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .opacity(showContent ? 1 : 0)
                .animation(.easeInOut(duration: 1.0).delay(0.7), value: showContent)
            }
            
            Spacer()
            
            // 引导提示
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                        .scaleEffect(animateIcon ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateIcon)
                    
                    Text("点击下方按钮开始创建")
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(Color.blue.opacity(0.1))
                        .overlay(
                            Capsule()
                                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                        )
                )
                .opacity(showContent ? 1 : 0)
                .animation(.easeInOut(duration: 1.0).delay(1.0), value: showContent)
                
                Text("让每次旅行都充满期待 ✨")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .opacity(showContent ? 1 : 0)
                    .animation(.easeInOut(duration: 1.0).delay(1.2), value: showContent)
            }
            .padding(.bottom, 30)
        }
        .padding(.horizontal, 40)
        .onAppear {
            animateIcon = true
            showContent = true
        }
    }
}

struct TripListView: View {
    @ObservedObject var tripStore: TripStore
    @State private var isRefreshing = false
    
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
        .refreshable {
            await refreshTrips()
        }
    }
    
    @MainActor
    private func refreshTrips() async {
        isRefreshing = true
        
        // 模拟网络请求延迟
        await withCheckedContinuation { continuation in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                continuation.resume()
            }
        }
        
        // 重新加载行程数据（这里可以添加实际的数据同步逻辑）
        tripStore.objectWillChange.send()
        
        isRefreshing = false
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
    
    // 根据目的地生成背景图案
    var destinationPattern: some View {
        let destination = trip.destination.lowercased()
        
        if destination.contains("东京") || destination.contains("tokyo") || destination.contains("日本") || destination.contains("japan") {
            return AnyView(
                HStack {
                    Spacer()
                    VStack {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.pink.opacity(0.08))
                            .rotationEffect(.degrees(15))
                        Spacer()
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
            )
        } else if destination.contains("巴黎") || destination.contains("paris") || destination.contains("法国") || destination.contains("france") {
            return AnyView(
                HStack {
                    Spacer()
                    VStack {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.blue.opacity(0.08))
                            .rotationEffect(.degrees(-10))
                        Spacer()
                    }
                    .padding(.trailing, 25)
                    .padding(.top, 15)
                }
            )
        } else if destination.contains("纽约") || destination.contains("new york") || destination.contains("美国") || destination.contains("usa") {
            return AnyView(
                HStack {
                    Spacer()
                    VStack {
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 55))
                            .foregroundColor(.orange.opacity(0.08))
                        Spacer()
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
            )
        } else {
            return AnyView(
                HStack {
                    Spacer()
                    VStack {
                        Image(systemName: "mountain.2.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green.opacity(0.08))
                            .rotationEffect(.degrees(5))
                        Spacer()
                    }
                    .padding(.trailing, 25)
                    .padding(.top, 15)
                }
            )
        }
    }
    
    var body: some View {
        Button(action: {
            showTripAxis = true
        }) {
            VStack(spacing: 0) {
                // 主要信息区域
                ZStack {
                    // 背景图案
                    destinationPattern
                    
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
                            
                            // 右侧状态信息 - 整合标签
                            VStack(alignment: .trailing, spacing: 6) {
                                if !isPast {
                                    HStack(spacing: 8) {
                                        // 出发状态标签
                                        if trip.daysUntilDeparture > 0 {
                                            HStack(spacing: 4) {
                                                Text("\(trip.daysUntilDeparture)天后出发")
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.blue)
                                            }
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.blue.opacity(0.1))
                                            .clipShape(Capsule())
                                        } else if trip.daysUntilDeparture == 0 {
                                            HStack(spacing: 4) {
                                                Text("今天出发")
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.green)
                                            }
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.green.opacity(0.1))
                                            .clipShape(Capsule())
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
                                        
                                        // 行程天数标签
                                        Text("共\(trip.duration)天")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.gray.opacity(0.1))
                                            .clipShape(Capsule())
                                    }
                                } else {
                                    HStack(spacing: 8) {
                                        Text("已完成")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.gray)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.gray.opacity(0.1))
                                            .clipShape(Capsule())
                                        
                                        Text("共\(trip.duration)天")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.gray.opacity(0.1))
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    
                        // 进度条区域 - 环形进度条
                        if !isPast {
                            HStack(spacing: 12) {
                                // 环形进度条
                                ZStack {
                                    Circle()
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 3)
                                        .frame(width: 40, height: 40)
                                    
                                    Circle()
                                        .trim(from: 0, to: progressValue)
                                        .stroke(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                                        )
                                        .frame(width: 40, height: 40)
                                        .rotationEffect(.degrees(-90))
                                        .animation(.easeInOut(duration: 0.8), value: progressValue)
                                    
                                    Text("\(Int(progressValue * 100))%")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                }
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption2)
                                            .foregroundColor(.green)
                                        Text("准备进度")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Text("\(completedTasksCount)/\(totalTasksCount) 项任务")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.primary)
                                }
                                
                                Spacer()
                            }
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
                _Concurrency.Task {
                    await tripStore.deleteTrip(trip)
                }
            }
        }
        .sheet(isPresented: $showTripAxis) {
            TripAxisView(tripStore: tripStore, trip: trip)
                .environmentObject(tripStore)
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(tripStore: TripStore())
    }
}