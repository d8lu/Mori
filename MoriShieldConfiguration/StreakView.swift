//
//  StreakView.swift
//  Mori
//
//  Created on 2026-03-07.
//

import SwiftUI

struct StreakView: View {
    @State private var currentStreak = 0
    @State private var longestStreak = 0
    @State private var todayUsage = 0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                Text("Your Streak")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                // Current Streak Card
                VStack(spacing: 16) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            currentStreak > 0 ?
                                .linearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom) :
                                .linearGradient(colors: [.gray, .gray.opacity(0.5)], startPoint: .top, endPoint: .bottom)
                        )
                        .symbolEffect(.bounce, value: currentStreak)
                    
                    Text("\(currentStreak)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundStyle(currentStreak > 0 ? .primary : .secondary)
                    
                    Text(currentStreak == 1 ? "Day Streak" : "Days Streak")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    
                    if currentStreak == longestStreak && currentStreak > 0 {
                        HStack {
                            Image(systemName: "trophy.fill")
                            Text("Personal Best!")
                        }
                        .font(.headline)
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.yellow.opacity(0.2))
                        .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                .padding(.horizontal)
                
                // Stats Grid
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "trophy.fill",
                            title: "Best Streak",
                            value: "\(longestStreak)",
                            color: .yellow
                        )
                        
                        StatCard(
                            icon: "clock.fill",
                            title: "Today's Usage",
                            value: "\(todayUsage) min",
                            color: .blue
                        )
                    }
                    
                    InfoCard(
                        icon: "lightbulb.fill",
                        title: "How it works",
                        description: "Apps lock after 15 minutes of use. Keep your streak by closing the app. Breaking to continue resets your streak to 0.",
                        color: .purple
                    )
                    
                    if currentStreak >= 7 {
                        InfoCard(
                            icon: "party.popper.fill",
                            title: "Amazing!",
                            description: "You've maintained your streak for a full week! Keep up the great work!",
                            color: .green
                        )
                    }
                }
                .padding(.horizontal)
                
                // Motivation Section
                VStack(spacing: 12) {
                    Text("Keep Going!")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 8) {
                        MotivationRow(days: 7, achieved: currentStreak >= 7)
                        MotivationRow(days: 14, achieved: currentStreak >= 14)
                        MotivationRow(days: 30, achieved: currentStreak >= 30)
                        MotivationRow(days: 100, achieved: currentStreak >= 100)
                    }
                }
                .padding()
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onAppear {
            loadData()
        }
        .onReceive(timer) { _ in
            loadData()
        }
    }
    
    private func loadData() {
        currentStreak = ScreenTimeManager.shared.currentStreak
        longestStreak = ScreenTimeManager.shared.longestStreak
        todayUsage = ScreenTimeManager.shared.todayUsageMinutes
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct InfoCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct MotivationRow: View {
    let days: Int
    let achieved: Bool
    
    var body: some View {
        HStack {
            Image(systemName: achieved ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(achieved ? .green : .secondary)
            
            Text("\(days) day streak")
                .foregroundStyle(achieved ? .primary : .secondary)
            
            Spacer()
            
            if achieved {
                Image(systemName: "crown.fill")
                    .foregroundStyle(.yellow)
            }
        }
        .font(.subheadline)
    }
}

#Preview {
    StreakView()
}
