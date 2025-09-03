//
//  HomeView.swift
//  Iter
//
//  Created by zhetaoWang on 2025/9/4.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var tripStore = TripStore()
    @State private var showingCreateTrip = false
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    // 主要内容区域
                    if tripStore.trips.isEmpty {
                        EmptyStateView()
                    } else {
                        TripListView(tripStore: tripStore)
                    }
                }
                
                // 悬浮的创建按钮
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showingCreateTrip = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("我的行程")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showingCreateTrip) {
            CreateTripView(tripStore: tripStore)
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "airplane.departure")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("还没有行程")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("点击下方的 + 按钮创建你的第一个行程")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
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
            .padding(.bottom, 100) // 为悬浮按钮留出空间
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.destination)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(trip.dateRangeString)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if !isPast {
                        Text("\(trip.daysUntilDeparture)天后出发")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .clipShape(Capsule())
                    }
                    
                    Text("\(trip.duration)天")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        .opacity(isPast ? 0.7 : 1.0)
        .contextMenu {
            Button("删除", role: .destructive) {
                tripStore.deleteTrip(trip)
            }
        }
    }
}

#Preview {
    HomeView()
}