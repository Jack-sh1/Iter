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
    
    // 热门目的地选项
    private let popularDestinations = [
        "东京, 日本", "首尔, 韩国", "曼谷, 泰国", "新加坡",
        "巴黎, 法国", "伦敦, 英国", "纽约, 美国", "洛杉矶, 美国",
        "悉尼, 澳大利亚", "台北, 台湾", "香港", "澳门"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 标题区域
                    VStack(spacing: 8) {
                        Image(systemName: "airplane.departure")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        
                        Text("创建新行程")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("填写行程信息，开始你的旅行规划")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 20) {
                        // 目的地输入
                        VStack(alignment: .leading, spacing: 8) {
                            Text("目的地")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            TextField("请输入目的地", text: $destination)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.body)
                            
                            // 热门目的地选择
                            Text("热门目的地")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                                ForEach(popularDestinations, id: \.self) { dest in
                                    Button(action: {
                                        destination = dest
                                    }) {
                                        Text(dest)
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(destination == dest ? Color.blue : Color.gray.opacity(0.2))
                                            .foregroundColor(destination == dest ? .white : .primary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        
                        // 出发日期
                        VStack(alignment: .leading, spacing: 8) {
                            Text("出发日期")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            DatePicker(
                                "出发日期",
                                selection: $departureDate,
                                in: Date()...,
                                displayedComponents: .date
                            )
                            .datePickerStyle(CompactDatePickerStyle())
                            .onChange(of: departureDate) { newValue in
                                // 确保返程日期不早于出发日期
                                if returnDate < newValue {
                                    returnDate = newValue.addingTimeInterval(24 * 60 * 60)
                                }
                            }
                        }
                        
                        // 返程日期
                        VStack(alignment: .leading, spacing: 8) {
                            Text("返程日期")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            DatePicker(
                                "返程日期",
                                selection: $returnDate,
                                in: departureDate...,
                                displayedComponents: .date
                            )
                            .datePickerStyle(CompactDatePickerStyle())
                        }
                        
                        // 行程信息预览
                        if !destination.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("行程预览")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(destination)
                                            .font(.title3)
                                            .fontWeight(.semibold)
                                        
                                        let formatter = DateFormatter()
                                        let _ = formatter.dateFormat = "MM月dd日"
                                        Text("\(formatter.string(from: departureDate)) - \(formatter.string(from: returnDate))")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    let duration = Calendar.current.dateComponents([.day], from: departureDate, to: returnDate).day! + 1
                                    Text("\(duration)天")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                }
                                .padding(16)
                                .background(Color.blue.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 20)
                    
                    // 创建按钮
                    Button(action: createTrip) {
                        Text("生成我的行程轴")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(isFormValid ? Color.blue : Color.gray)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(!isFormValid)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
        .alert("提示", isPresented: $showingAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(alertMessage)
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
        dismiss()
    }
}

#Preview {
    CreateTripView(tripStore: TripStore())
}