//
//  ScreenTimeStatsView.swift
//  Mori
//
//  Created on 2026-02-22.
//

import SwiftUI
internal import Combine
import OSLog


struct ScreenTimeStatsView: View {
    // Automatically updates when UserDefaults changes!
    @AppStorage(totalMinutesKey, store: UserDefaults(suiteName: suiteName))
    private var lifetimeMinutes: Int = 0
    
    @State private var todayMinutes: Int = 0
    @State private var thisWeekMinutes: Int = 0
    @State private var thisMonthMinutes: Int = 0
    @State private var thisYearMinutes: Int = 0
    
    let sharedDefaults = UserDefaults(suiteName: suiteName)
    let logger = Logger()
    
    
    // Poll timestamps less frequently (every 5 seconds instead of every 1)
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Hero stat - Lifetime wasted
                    VStack(spacing: 8) {
                        Text("Total Time Wasted")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        
                        Text(formatTime(minutes: lifetimeMinutes))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundStyle(.red)
                        
                        Text("of your life")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.red.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Time period breakdown
                    VStack(spacing: 16) {
                        StatRow(period: "Today", minutes: todayMinutes)
                        StatRow(period: "This Week", minutes: thisWeekMinutes)
                        StatRow(period: "This Month", minutes: thisMonthMinutes)
                        StatRow(period: "This Year", minutes: thisYearMinutes)
                        Button("Test Log") {
                            logger.error("ballsack MORI")
                        }
                    }
                    
                    // Fun/horrifying facts
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reality Check")
                            .font(.headline)
                        
                        if lifetimeMinutes > 0 {
                            FactRow(
                                icon: "film",
                                text: "That's \(lifetimeMinutes / 120) movies you could have watched"
                            )
                            FactRow(
                                icon: "book",
                                text: "Or \(lifetimeMinutes / 30) books you could have read"
                            )
                            FactRow(
                                icon: "figure.walk",
                                text: "Or \(lifetimeMinutes / 60) hours of exercise"
                            )
                            
                            if lifetimeMinutes >= 1440 {
                                FactRow(
                                    icon: "calendar",
                                    text: "That's \(lifetimeMinutes / 1440) full days of your life",
                                    color: .red
                                )
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.orange.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Debug info
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Debug Info")
                            .font(.headline)
                        
                        Text("Lifetime total: \(lifetimeMinutes) minutes")
                            .font(.caption.monospaced())
                        
                        Text("Total timestamps: \((sharedDefaults?.array(forKey: "usageTimestamps") as? [Date] ?? []).count)")
                            .font(.caption.monospaced())
                        
                        if let lastTimestamp = (sharedDefaults?.array(forKey: "usageTimestamps") as? [Date])?.last {
                            Text("Last event: \(lastTimestamp.formatted(date: .omitted, time: .standard))")
                                .font(.caption.monospaced())
                                .foregroundStyle(.green)
                        } else {
                            Text("Last event: None yet")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        
                        Text("Today's events: \(todayMinutes)")
                            .font(.caption.monospaced())
                    }
                    .padding()
                    .background(.blue.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Button("Reset All Stats (Debug)") {
                        sharedDefaults?.set(0, forKey: totalMinutesKey)
                        sharedDefaults?.set([], forKey: "usageTimestamps")
                    }
                    .foregroundStyle(.red)
                    .font(.caption)
                }
                .padding()
            }
            .navigationTitle("Screen Time Waste")
            
        }
    }
    
    
    func formatTime(minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)m"
        } else if minutes < 1440 {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        } else {
            let days = minutes / 1440
            let hours = (minutes % 1440) / 60
            return "\(days)d \(hours)h"
        }
    }
}

struct StatRow: View {
    let period: String
    let minutes: Int
    
    var body: some View {
        HStack {
            Text(period)
                .font(.body)
            Spacer()
            Text(formatTime(minutes: minutes))
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    func formatTime(minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)m"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        }
    }
}

struct FactRow: View {
    let icon: String
    let text: String
    var color: Color = .orange
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    ScreenTimeStatsView()
}
