//
//  HomeView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = StretchViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Last Played Routine (if available)
                if let lastRoutine = viewModel.lastPlayedRoutine {
                    NavigationLink(destination: PlayerView(routine: lastRoutine, stretchViewModel: viewModel)) {
                        HomeOptionCard(
                            title: "Replay: \(lastRoutine.name)",
                            subtitle: "\(lastRoutine.stretches.count) stretches • \(viewModel.formatDuration(lastRoutine.totalDuration))",
                            icon: "repeat",
                            color: .purple
                        )
                    }
                }
                
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "figure.flexibility")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    Text("Stretch App")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("Create and play custom stretch routines")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                
                // Main Options
                VStack(spacing: 16) {
                    NavigationLink(destination: StretchBankView(viewModel: viewModel)) {
                        HomeOptionCard(
                            title: "Browse Stretches",
                            subtitle: "Explore and manage stretch library",
                            icon: "list.bullet",
                            color: .green
                        )
                    }
                    
                    NavigationLink(destination: RoutineBuilderView(viewModel: viewModel)) {
                        HomeOptionCard(
                            title: "Create Routine",
                            subtitle: "Build a custom stretch routine",
                            icon: "plus.circle",
                            color: .blue
                        )
                    }
                    
                    NavigationLink(destination: SavedRoutinesView(viewModel: viewModel)) {
                        HomeOptionCard(
                            title: "My Routines",
                            subtitle: "View and play saved routines",
                            icon: "folder",
                            color: .orange
                        )
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Home")
            .navigationBarHidden(true)
        }
    }
}

struct HomeOptionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    HomeView()
}
