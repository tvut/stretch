//
//  SavedRoutinesView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct SavedRoutinesView: View {
    @ObservedObject var viewModel: StretchViewModel
    @State private var showingDeleteAlert = false
    @State private var routineToDelete: StretchRoutine?
    @State private var routineToEdit: StretchRoutine?
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.savedRoutines.isEmpty {
                    EmptyRoutinesView()
                } else {
                    List(viewModel.savedRoutines, id: \.id) { routine in
                        NavigationLink(destination: PlayerView(routine: routine, stretchViewModel: viewModel)) {
                            RoutineRowView(routine: routine, viewModel: viewModel)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button("Edit") {
                                routineToEdit = routine
                            }
                            .tint(.blue)
                            
                            Button("Delete") {
                                routineToDelete = routine
                                showingDeleteAlert = true
                            }
                            .tint(.red)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("My Routines")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Delete Routine", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let routine = routineToDelete {
                    viewModel.deleteRoutine(routine)
                    routineToDelete = nil
                }
            }
            Button("Cancel", role: .cancel) {
                routineToDelete = nil
            }
        } message: {
            if let routine = routineToDelete {
                Text("Are you sure you want to delete '\(routine.name)'? This action cannot be undone.")
            }
        }
        .sheet(item: $routineToEdit) { routine in
            EditRoutineView(viewModel: viewModel, routine: routine)
        }
    }
}

struct EmptyRoutinesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Routines Yet")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Create your first stretch routine to get started")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct RoutineRowView: View {
    let routine: StretchRoutine
    @ObservedObject var viewModel: StretchViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Routine icon
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.orange.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "figure.flexibility")
                        .font(.system(size: 24))
                        .foregroundColor(.orange)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(routine.name)
                    .font(.headline)
                    .fontWeight(.medium)
                
                HStack {
                    Text("\(routine.stretches.count) stretches")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(viewModel.formatDuration(routine.totalDuration))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
            }
            
            Spacer()
            
            Image(systemName: "play.circle")
                .font(.title2)
                .foregroundColor(.blue)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SavedRoutinesView(viewModel: StretchViewModel())
}
