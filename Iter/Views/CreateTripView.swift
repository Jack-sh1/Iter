//
//  CreateTripView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

// MARK: - Color Extensions
extension Color {
    static let primaryGradientStart = Color(red: 0.2, green: 0.6, blue: 1.0)
    static let primaryGradientEnd = Color(red: 0.4, green: 0.8, blue: 1.0)
    static let secondaryGradientStart = Color(red: 1.0, green: 0.6, blue: 0.2)
    static let secondaryGradientEnd = Color(red: 1.0, green: 0.8, blue: 0.4)
    static let accentPink = Color(red: 1.0, green: 0.4, blue: 0.6)
    static let accentPurple = Color(red: 0.6, green: 0.4, blue: 1.0)
    static let cardBackground = Color.themeBackground
    static let softShadow = Color.black.opacity(0.1)
    
    // 深色模式适配的颜色
    static var darkModeCardBackground: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? 
                UIColor.systemGray6 : UIColor.systemBackground
        })
    }
    
    static var darkModeSecondaryBackground: Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? 
                UIColor.systemGray5 : UIColor.systemGray6
        })
    }
}

struct CreateTripView: View {
    @ObservedObject var tripStore: TripStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var destination = ""
    @State private var departureDate = Date()
    @State private var returnDate = Date().addingTimeInterval(7 * 24 * 60 * 60) // 默认7天后
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showTripAxis = false
    @State private var createdTrip: Trip? = nil
    @State private var isCreatingTrip = false
    @State private var showingDatePicker = false
    @State private var isSelectingDepartureDate = true
    
    // 模板系统
    @StateObject private var templateStore = TemplateStore.shared
    
    // 热门目的地选项
    private let popularDestinations = [
        "东京, 日本", "首尔, 韩国", "曼谷, 泰国", "新加坡",
        "巴黎, 法国", "伦敦, 英国", "纽约, 美国", "洛杉矶, 美国",
        "悉尼, 澳大利亚", "台北, 台湾", "香港", "澳门"
    ]
    
    // 智能推荐相关
    private var recentDestinations: [String] {
        // 从tripStore获取最近的目的地
        Array(Set(tripStore.trips.suffix(5).map { $0.destination })).prefix(4).map { String($0) }
    }
    
    private var personalizedRecommendations: [String] {
        // 基于用户历史行程的个性化推荐
        let userDestinations = Set(tripStore.trips.map { $0.destination })
        let recommendations = [
            "京都, 日本", "大阪, 日本", "釜山, 韩国", "济州岛, 韩国",
            "清迈, 泰国", "普吉岛, 泰国", "吉隆坡, 马来西亚", "巴厘岛, 印尼",
            "罗马, 意大利", "阿姆斯特丹, 荷兰", "巴塞罗那, 西班牙", "旧金山, 美国"
        ]
        return recommendations.filter { !userDestinations.contains($0) }.prefix(4).map { String($0) }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        // 顶部标题区域
                        VStack(spacing: 0) {
                            ZStack {
                                // 背景渐变
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.primaryGradientStart.opacity(0.08),
                                        Color.primaryGradientEnd.opacity(0.04),
                                        Color.darkModeCardBackground
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                
                                // 装饰性圆圈
                                VStack {
                                    HStack {
                                        Spacer()
                                        Circle()
                                            .fill(Color.primaryGradientStart.opacity(0.1))
                                            .frame(width: 120, height: 120)
                                            .blur(radius: 20)
                                            .offset(x: 40, y: -20)
                                    }
                                    Spacer()
                                }
                                
                                VStack(spacing: 20) {
                                    Spacer(minLength: 50)
                                    
                                    // 图标和标题
                                    VStack(spacing: 16) {
                                        ZStack {
                                            // 外层光晕
                                            Circle()
                                                .fill(Color.primaryGradientStart.opacity(0.2))
                                                .frame(width: 100, height: 100)
                                                .blur(radius: 10)
                                            
                                            // 主圆圈
                                            Circle()
                                                .fill(LinearGradient(
                                                    gradient: Gradient(colors: [Color.primaryGradientStart, Color.primaryGradientEnd]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ))
                                                .frame(width: 80, height: 80)
                                                .shadow(color: Color.primaryGradientStart.opacity(0.3), radius: 10, x: 0, y: 5)
                                            
                                            Image(systemName: "airplane.departure")
                                                .font(.system(size: 32, weight: .medium))
                                                .foregroundColor(.white)
                                        }
                                        
                                        VStack(spacing: 8) {
                                            Text("创建新行程")
                                                .font(.largeTitle)
                                                .fontWeight(.bold)
                                                .foregroundStyle(LinearGradient(
                                                    gradient: Gradient(colors: [Color.primaryGradientStart, Color.primaryGradientEnd]),
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                ))
                                            
                                            Text("填写基本信息，开始你的旅行规划")
                                                .font(.body)
                                                .foregroundColor(.secondary)
                                                .multilineTextAlignment(.center)
                                        }
                                    }
                                    
                                    Spacer(minLength: 50)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 280)
                        
                        // 表单区域
                        VStack(spacing: 32) {
                            // 目的地输入区域
                            VStack(alignment: .leading, spacing: 20) {
                                HStack {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(.blue)
                                        .font(.title3)
                                    Text("目的地")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                }
                                
                                // 简化的输入框设计
                                VStack(alignment: .leading, spacing: 0) {
                                    TextField("请输入目的地城市", text: $destination)
                                        .font(.body)
                                        .padding(.vertical, 16)
                                        .padding(.horizontal, 4)
                                        .background(Color.clear)
                                        .scaleEffect(destination.isEmpty ? 1.0 : 1.02)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: destination.isEmpty)
                                    
                                    // 底线设计
                                    Rectangle()
                                        .fill(destination.isEmpty ? Color(.systemGray4) : Color.blue)
                                        .frame(height: destination.isEmpty ? 1 : 2)
                                        .animation(.easeInOut(duration: 0.2), value: destination.isEmpty)
                                        .shadow(color: destination.isEmpty ? Color.clear : Color.blue.opacity(0.3), radius: destination.isEmpty ? 0 : 4, x: 0, y: destination.isEmpty ? 0 : 2)
                                        .animation(.easeInOut(duration: 0.3), value: destination.isEmpty)
                                }
                                
                                // 智能推荐区域
                                VStack(alignment: .leading, spacing: 20) {
                                    // 历史搜索
                                    if !recentDestinations.isEmpty {
                                        VStack(alignment: .leading, spacing: 16) {
                                            HStack {
                                                ZStack {
                                                    Circle()
                                                        .fill(Color.orange.opacity(0.15))
                                                        .frame(width: 32, height: 32)
                                                    
                                                    Image(systemName: "clock.arrow.circlepath")
                                                        .foregroundColor(.orange)
                                                        .font(.system(size: 16, weight: .medium))
                                                }
                                                
                                                Text("最近搜索")
                                                    .font(.headline)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.primary)
                                                Spacer()
                                            }
                                            
                                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                                                ForEach(recentDestinations, id: \.self) { dest in
                                                    Button(action: {
                                                        destination = dest
                                                    }) {
                                                        Text(dest.components(separatedBy: ",").first ?? dest)
                                                            .font(.subheadline)
                                                            .fontWeight(.medium)
                                                            .foregroundColor(destination == dest ? .white : .orange)
                                                            .padding(.horizontal, 16)
                                                            .padding(.vertical, 12)
                                                            .background(
                                                                RoundedRectangle(cornerRadius: 20)
                                                                    .fill(destination == dest ? 
                                                                        LinearGradient(gradient: Gradient(colors: [Color.orange, Color.orange.opacity(0.8)]), startPoint: .leading, endPoint: .trailing) :
                                                                        LinearGradient(gradient: Gradient(colors: [Color.orange.opacity(0.1), Color.orange.opacity(0.05)]), startPoint: .leading, endPoint: .trailing)
                                                                    )
                                                                    .overlay(
                                                                        RoundedRectangle(cornerRadius: 20)
                                                                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                                                                    )
                                                            )
                                                            .shadow(color: destination == dest ? Color.orange.opacity(0.3) : Color.softShadow, radius: destination == dest ? 8 : 4, x: 0, y: destination == dest ? 4 : 2)
                                                    }
                                                    .buttonStyle(PlainButtonStyle())
                                                    .scaleEffect(destination == dest ? 1.05 : 1.0)
                                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: destination)
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                    .padding(.vertical, 20)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.darkModeCardBackground)
                                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                                    )
                                    }
                                    
                                    // 猜你喜欢
                                    if !personalizedRecommendations.isEmpty {
                                        VStack(alignment: .leading, spacing: 16) {
                                            HStack {
                                                ZStack {
                                                    Circle()
                                                        .fill(Color.accentPink.opacity(0.15))
                                                        .frame(width: 32, height: 32)
                                                    
                                                    Image(systemName: "heart.fill")
                                                        .foregroundColor(.accentPink)
                                                        .font(.system(size: 16, weight: .medium))
                                                }
                                                
                                                Text("猜你喜欢")
                                                    .font(.headline)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.primary)
                                                Spacer()
                                            }
                                            
                                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                                                ForEach(personalizedRecommendations, id: \.self) { dest in
                                                    Button(action: {
                                                        destination = dest
                                                    }) {
                                                        Text(dest.components(separatedBy: ",").first ?? dest)
                                                            .font(.subheadline)
                                                            .fontWeight(.medium)
                                                            .foregroundColor(destination == dest ? .white : .accentPink)
                                                            .padding(.horizontal, 16)
                                                            .padding(.vertical, 12)
                                                            .background(
                                                                RoundedRectangle(cornerRadius: 20)
                                                                    .fill(destination == dest ? 
                                                                        LinearGradient(gradient: Gradient(colors: [Color.accentPink, Color.accentPink.opacity(0.8)]), startPoint: .leading, endPoint: .trailing) :
                                                                        LinearGradient(gradient: Gradient(colors: [Color.accentPink.opacity(0.1), Color.accentPink.opacity(0.05)]), startPoint: .leading, endPoint: .trailing)
                                                                    )
                                                                    .overlay(
                                                                        RoundedRectangle(cornerRadius: 20)
                                                                            .stroke(Color.accentPink.opacity(0.3), lineWidth: 1)
                                                                    )
                                                            )
                                                            .shadow(color: destination == dest ? Color.accentPink.opacity(0.3) : Color.softShadow, radius: destination == dest ? 8 : 4, x: 0, y: destination == dest ? 4 : 2)
                                                    }
                                                    .buttonStyle(PlainButtonStyle())
                                                    .scaleEffect(destination == dest ? 1.05 : 1.0)
                                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: destination)
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 20)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(Color.darkModeCardBackground)
                                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                                        )
                                    }
                                    
                                    // 热门目的地
                                    VStack(alignment: .leading, spacing: 16) {
                                        HStack {
                                            ZStack {
                                                Circle()
                                                    .fill(Color.red.opacity(0.15))
                                                    .frame(width: 32, height: 32)
                                                
                                                Image(systemName: "flame.fill")
                                                    .foregroundColor(.red)
                                                    .font(.system(size: 16, weight: .medium))
                                            }
                                            
                                            Text("热门目的地")
                                                .font(.headline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.primary)
                                            Spacer()
                                        }
                                        
                                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 12) {
                                            ForEach(popularDestinations.prefix(6), id: \.self) { dest in
                                                Button(action: {
                                                    destination = dest
                                                }) {
                                                    Text(dest.components(separatedBy: ",").first ?? dest)
                                                        .font(.subheadline)
                                                        .fontWeight(.medium)
                                                        .foregroundColor(destination == dest ? .white : .primaryGradientStart)
                                                        .padding(.horizontal, 14)
                                                        .padding(.vertical, 10)
                                                        .background(
                                                            RoundedRectangle(cornerRadius: 18)
                                                                .fill(destination == dest ? 
                                                                    LinearGradient(gradient: Gradient(colors: [Color.primaryGradientStart, Color.primaryGradientEnd]), startPoint: .leading, endPoint: .trailing) :
                                                                    LinearGradient(gradient: Gradient(colors: [Color.primaryGradientStart.opacity(0.1), Color.primaryGradientEnd.opacity(0.05)]), startPoint: .leading, endPoint: .trailing)
                                                                )
                                                                .overlay(
                                                                    RoundedRectangle(cornerRadius: 18)
                                                                        .stroke(Color.primaryGradientStart.opacity(0.3), lineWidth: 1)
                                                                )
                                                        )
                                                        .shadow(color: destination == dest ? Color.primaryGradientStart.opacity(0.3) : Color.softShadow, radius: destination == dest ? 6 : 3, x: 0, y: destination == dest ? 3 : 1)
                                                }
                                                .buttonStyle(PlainButtonStyle())
                                                .scaleEffect(destination == dest ? 1.05 : 1.0)
                                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: destination)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                        .padding(.vertical, 20)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(Color.darkModeCardBackground)
                                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                                        )
                                }
                            }
                            
                            // 日期选择区域
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.primaryGradientStart.opacity(0.15))
                            .frame(width: 32, height: 32)
                            .scaleEffect(1.0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showingDatePicker)
                        
                        Image(systemName: "calendar")
                            .foregroundColor(.primaryGradientStart)
                            .font(.system(size: 16, weight: .medium))
                            .rotationEffect(.degrees(showingDatePicker ? 10 : 0))
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingDatePicker)
                    }
                    
                    Text("行程日期")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    Spacer()
                }
                
                // 日期选择区域
                HStack(spacing: 16) {
                    // 出发日期按钮
                    Button(action: {
                        isSelectingDepartureDate = true
                        showingDatePicker = true
                    }) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "calendar.badge.plus")
                                    .foregroundColor(.primaryGradientStart)
                                    .font(.system(size: 14, weight: .medium))
                                    .scaleEffect(isSelectingDepartureDate && showingDatePicker ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showingDatePicker)
                                Text("出发日期")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption2)
                                    .rotationEffect(.degrees(isSelectingDepartureDate && showingDatePicker ? 90 : 0))
                                    .animation(.easeInOut(duration: 0.2), value: showingDatePicker)
                            }
                            
                            Text(formatDate(departureDate))
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkModeCardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.primaryGradientStart.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                        .scaleEffect(isSelectingDepartureDate && showingDatePicker ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingDatePicker)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // 返程日期按钮
                    Button(action: {
                        isSelectingDepartureDate = false
                        showingDatePicker = true
                    }) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Image(systemName: "calendar.badge.minus")
                                    .foregroundColor(.primaryGradientEnd)
                                    .font(.system(size: 14, weight: .medium))
                                    .scaleEffect(!isSelectingDepartureDate && showingDatePicker ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showingDatePicker)
                                Text("返程日期")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption2)
                                    .rotationEffect(.degrees(!isSelectingDepartureDate && showingDatePicker ? 90 : 0))
                                    .animation(.easeInOut(duration: 0.2), value: showingDatePicker)
                            }
                            
                            Text(formatDate(returnDate))
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.darkModeCardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.primaryGradientEnd.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                        .scaleEffect(!isSelectingDepartureDate && showingDatePicker ? 1.05 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingDatePicker)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                                
                                // 行程时长显示 - 隐藏
                                // if !destination.isEmpty {
                                //     let duration = Calendar.current.dateComponents([.day], from: departureDate, to: returnDate).day! + 1
                                //     HStack {
                                //         Image(systemName: "clock.fill")
                                //             .foregroundColor(.orange)
                                //             .scaleEffect(1.0)
                                //             .animation(.spring(response: 0.4, dampingFraction: 0.6).repeatCount(3, autoreverses: true), value: duration)
                                //         Text("行程时长: \(duration) 天")
                                //             .font(.subheadline)
                                //             .fontWeight(.medium)
                                //         Spacer()
                                //         Text(destination)
                                //             .font(.subheadline)
                                //             .fontWeight(.medium)
                                //             .foregroundColor(.blue)
                                //     }
                                //     .padding(12)
                                //     .background(Color.darkModeSecondaryBackground)
                                //     .clipShape(RoundedRectangle(cornerRadius: 10))
                                //     .scaleEffect(1.0)
                                //     .opacity(1.0)
                                //     .transition(.asymmetric(
                                //         insertion: .scale.combined(with: .opacity).animation(.spring(response: 0.5, dampingFraction: 0.7)),
                                //         removal: .scale.combined(with: .opacity).animation(.easeInOut(duration: 0.3))
                                //     ))
                                // }
                            }
                            
                            // 底部留白，为按钮预留空间
                            Spacer(minLength: 120)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                    }
                }
                
                // 底部固定按钮 - 使用SafeArea和键盘避让
                VStack(spacing: 16) {
                    Button(action: createTrip) {
                        HStack(spacing: 12) {
                            if isCreatingTrip {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.9)
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.2))
                                        .frame(width: 32, height: 32)
                                    
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                            }
                            
                            Text(isCreatingTrip ? "正在生成中..." : "生成我的行程轴")
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            ZStack {
                                // 主渐变背景
                                LinearGradient(
                                    gradient: Gradient(colors: (isFormValid && !isCreatingTrip) ? [Color.primaryGradientStart, Color.primaryGradientEnd] : [Color.gray, Color.gray.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                
                                // 光泽效果
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.white.opacity(0.3), Color.clear]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: (isFormValid && !isCreatingTrip) ? Color.primaryGradientStart.opacity(0.4) : .clear, radius: 12, x: 0, y: 6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.white.opacity(0.3), Color.clear]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                    }
                    .disabled(!isFormValid || isCreatingTrip)
                    .scaleEffect((isFormValid && !isCreatingTrip) ? 1.0 : 0.98)
                    .animation(.easeInOut(duration: 0.2), value: isFormValid)
                    .animation(.easeInOut(duration: 0.2), value: isCreatingTrip)
                }
                .padding(.horizontal, 20)
                .padding(.bottom)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.darkModeCardBackground.opacity(0.8), Color.darkModeCardBackground]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark")
                                .font(.subheadline)
                            Text("取消")
                                .font(.subheadline)
                        }
                        .foregroundColor(.primary.opacity(0.7))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.darkModeCardBackground.opacity(0.8))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .alert("提示", isPresented: $showingAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .fullScreenCover(isPresented: $showTripAxis) {
            if let trip = createdTrip {
                TripAxisView(tripStore: tripStore, trip: trip)
                    .environmentObject(tripStore)
            }
        }
        .sheet(isPresented: $showingDatePicker) {
            NavigationView {
                DatePicker(
                    isSelectingDepartureDate ? "选择出发日期" : "选择返程日期",
                    selection: isSelectingDepartureDate ? $departureDate : $returnDate,
                    in: isSelectingDepartureDate ? Date()... : departureDate...,
                    displayedComponents: .date
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .navigationTitle(isSelectingDepartureDate ? "出发日期" : "返程日期")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("取消") {
                            showingDatePicker = false
                        }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("确定") {
                            if isSelectingDepartureDate && returnDate < departureDate {
                                returnDate = departureDate.addingTimeInterval(24 * 60 * 60)
                            }
                            showingDatePicker = false
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }
    
    private var isFormValid: Bool {
        !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        departureDate >= Calendar.current.startOfDay(for: Date()) &&
        returnDate > departureDate
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func createTrip() {
        let trimmedDestination = destination.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedDestination.isEmpty else {
            alertMessage = "请输入目的地"
            showingAlert = true
            return
        }
        
        guard departureDate >= Calendar.current.startOfDay(for: Date()) else {
            alertMessage = "出发日期不能早于今天"
            showingAlert = true
            return
        }
        
        guard returnDate > departureDate else {
            alertMessage = "返程日期必须晚于出发日期"
            showingAlert = true
            return
        }
        
        // 开始加载状态
        isCreatingTrip = true
        
        // 使用模板系统生成行程
        let workItem = DispatchWorkItem {
            // 创建基础行程
            var newTrip = Trip(
                destination: trimmedDestination,
                departureDate: departureDate,
                returnDate: returnDate
            )
            
            // 查找匹配的模板
            let matchCriteria = TemplateMatchCriteria(
                destination: trimmedDestination,
                tripType: .freeTravel, // 默认为自由行
                departureNationality: .chinaMainland // 默认为中国大陆
            )
            
            if let template = templateStore.getBestMatchTemplate(for: matchCriteria) {
                // 从模板生成任务
                let templateTasks = templateStore.createTasksFromTemplate(template, for: newTrip)
                
                // 将模板任务添加到行程中
                for task in templateTasks {
                    newTrip.addTask(task)
                }
                
                print("✅ 已应用模板: \(template.destination)，生成了 \(templateTasks.count) 个任务")
            } else {
                print("⚠️ 未找到匹配的模板，创建基础行程")
            }
            
            tripStore.addTrip(newTrip)
            createdTrip = newTrip
            isCreatingTrip = false
            showTripAxis = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: workItem)
    }
}

#Preview {
    CreateTripView(tripStore: TripStore())
}