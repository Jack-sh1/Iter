//
//  CreateTripView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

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
    
    // 热门目的地选项
    private let popularDestinations = [
        "东京, 日本", "首尔, 韩国", "曼谷, 泰国", "新加坡",
        "巴黎, 法国", "伦敦, 英国", "纽约, 美国", "洛杉矶, 美国",
        "悉尼, 澳大利亚", "台北, 台湾", "香港", "澳门"
    ]
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        // 顶部标题区域
                        VStack(spacing: 16) {
                            Spacer(minLength: 40)
                            
                            // 图标和标题
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(
                                            gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.05)]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "airplane.departure")
                                        .font(.system(size: 32, weight: .medium))
                                        .foregroundColor(.blue)
                                }
                                
                                VStack(spacing: 6) {
                                    Text("创建新行程")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                    
                                    Text("填写基本信息，开始你的旅行规划")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                            }
                            
                            Spacer(minLength: 40)
                        }
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color(.systemBackground), Color.blue.opacity(0.02)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        
                        // 表单区域
                        VStack(spacing: 24) {
                            // 目的地输入卡片
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(.blue)
                                        .font(.title3)
                                    Text("目的地")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                }
                                
                                TextField("请输入目的地城市", text: $destination)
                                    .font(.body)
                                    .padding(16)
                                    .background(Color(.systemGray6))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(destination.isEmpty ? Color.clear : Color.blue.opacity(0.3), lineWidth: 1)
                                    )
                                
                                // 热门目的地快选
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("热门目的地")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(.secondary)
                                    
                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                                        ForEach(popularDestinations.prefix(6), id: \.self) { dest in
                                            Button(action: {
                                                destination = dest
                                            }) {
                                                Text(dest.components(separatedBy: ",").first ?? dest)
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 8)
                                                    .background(destination == dest ? Color.blue : Color(.systemGray5))
                                                    .foregroundColor(destination == dest ? .white : .primary)
                                                    .clipShape(Capsule())
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                        }
                                    }
                                }
                            }
                            .padding(20)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                            
                            // 日期选择卡片
                            VStack(alignment: .leading, spacing: 20) {
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(.blue)
                                        .font(.title3)
                                    Text("行程日期")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.primary)
                                }
                                
                                VStack(spacing: 16) {
                                    // 出发日期
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("出发日期")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                        
                                        DatePicker(
                                            "出发日期",
                                            selection: $departureDate,
                                            in: Date()...,
                                            displayedComponents: .date
                                        )
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .padding(12)
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                        .onChange(of: departureDate) { newValue in
                                            if returnDate < newValue {
                                                returnDate = newValue.addingTimeInterval(24 * 60 * 60)
                                            }
                                        }
                                    }
                                    
                                    // 返程日期
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("返程日期")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                        
                                        DatePicker(
                                            "返程日期",
                                            selection: $returnDate,
                                            in: departureDate...,
                                            displayedComponents: .date
                                        )
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .padding(12)
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                }
                                
                                // 行程时长显示
                                if !destination.isEmpty {
                                    let duration = Calendar.current.dateComponents([.day], from: departureDate, to: returnDate).day! + 1
                                    HStack {
                                        Image(systemName: "clock.fill")
                                            .foregroundColor(.orange)
                                        Text("行程时长: \(duration) 天")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Spacer()
                                        Text(destination)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.blue)
                                    }
                                    .padding(12)
                                    .background(Color.orange.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                            .padding(20)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                            
                            Spacer(minLength: 30)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
                
                // 底部固定按钮
                VStack {
                    Spacer()
                    
                    VStack(spacing: 16) {
                        Button(action: createTrip) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .font(.headline)
                                Text("生成我的行程轴")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: isFormValid ? [Color.blue, Color.blue.opacity(0.8)] : [Color.gray, Color.gray.opacity(0.8)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: isFormValid ? .blue.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                        }
                        .disabled(!isFormValid)
                        .scaleEffect(isFormValid ? 1.0 : 0.98)
                        .animation(.easeInOut(duration: 0.2), value: isFormValid)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 34)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color(.systemBackground).opacity(0), Color(.systemBackground)]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 100)
                    )
                }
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
                        .foregroundColor(.secondary)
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
    }
    
    private var isFormValid: Bool {
        !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        departureDate >= Calendar.current.startOfDay(for: Date()) &&
        returnDate > departureDate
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
        
        let newTrip = Trip(
            destination: trimmedDestination,
            departureDate: departureDate,
            returnDate: returnDate
        )
        
        tripStore.addTrip(newTrip)
        createdTrip = newTrip
        showTripAxis = true
    }
}

#Preview {
    CreateTripView(tripStore: TripStore())
}