//
//  ContentView.swift
//  Mori
//
//  Created by David Lu on 2026-02-05.
//

import SwiftUI
import FamilyControls
import MoriUtils

struct ContentView: View {
    @State private var authorizationStatus: AuthorizationStatus = .notDetermined
    
    var body: some View {
        TabView {
            // Stats tab
            ScreenTimeStatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar")
                }
            
            // Setup tab
            SetupView()
                .tabItem {
                    Label("Setup", systemImage: "gear")
                }
        }
        .onAppear {
            checkAuthorizationStatus()
        }
    }
    
    func checkAuthorizationStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }
}

struct SetupView: View {
    @State private var authorizationStatus: AuthorizationStatus = .notDetermined
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Authorization status
                VStack(spacing: 12) {
                    Image(systemName: statusIcon)
                        .font(.system(size: 60))
                        .foregroundStyle(statusColor)
                    
                    Text(statusText)
                        .font(.headline)
                    
                    if authorizationStatus == .notDetermined {
                        Text("To track your screen time, we need permission to monitor app usage.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .padding()
                
                // Request permission button
                if authorizationStatus != .approved {
                    Button {
                        Task {
                            await requestPermission()
                        }
                    } label: {
                        Text("Request Permission")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                }
                
                // App selection (only show if approved)
                if authorizationStatus == .approved {
                    VStack(spacing: 16) {
                        Text("Select Apps to Track")
                            .font(.headline)
                        
                        Text("Choose the apps you consider \"time wasters\" (like Instagram, TikTok, etc.)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        SelectAppsView()
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Setup")
            .onAppear {
                checkStatus()
            }
        }
    }
    
    var statusIcon: String {
        switch authorizationStatus {
        case .approved: return "checkmark.circle.fill"
        case .denied: return "xmark.circle.fill"
        case .notDetermined: return "questionmark.circle.fill"
        @unknown default: return "questionmark.circle"
        }
    }
    
    var statusColor: Color {
        switch authorizationStatus {
        case .approved: return .green
        case .denied: return .red
        case .notDetermined: return .orange
        @unknown default: return .gray
        }
    }
    
    var statusText: String {
        switch authorizationStatus {
        case .approved: return "Permission Granted ✓"
        case .denied: return "Permission Denied"
        case .notDetermined: return "Permission Needed"
        @unknown default: return "Unknown Status"
        }
    }
    
    func requestPermission() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            checkStatus()
        } catch {
            print("Authorization failed: \(error)")
        }
    }
    
    func checkStatus() {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        print("Current Status: \(authorizationStatus)")
    }
}

#Preview {
    ContentView()
}

