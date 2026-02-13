//
//  RoutineBuilderView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct RoutineBuilderView: View {
    @ObservedObject var viewModel: StretchViewModel
    @State private var showingStretchBank = false
    @State private var showingSaveAlert = false
    @State private var routineName = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Routine Name Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Routine Name")
                        .font(.headline)
                    TextField("Enter routine name", text: $viewModel.routineName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                
                // Routine Summary
                if !viewModel.currentRoutineBuilder.isEmpty {
                    RoutineSummaryView(viewModel: viewModel)
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                }
                
                // Stretches List
                if viewModel.currentRoutineBuilder.isEmpty {
                    EmptyRoutineView()
                        .onTapGesture {
                            showingStretchBank = true
                        }
                } else {
                    List {
                        ForEach(viewModel.currentRoutineBuilder) { routineStretch in
                            RoutineStretchRowView(
                                routineStretch: routineStretch,
                                onRemove: {
                                    viewModel.removeFromRoutine(routineStretch)
                                }
                            )
                        }
                        .onMove(perform: viewModel.moveRoutineStretch)
                    }
                    .listStyle(PlainListStyle())
                    .environment(\.editMode, .constant(.active))
                }
                
                Spacer()
                
                // Bottom Actions
                VStack(spacing: 16) {
                    if !viewModel.currentRoutineBuilder.isEmpty {
                        Button("Save Routine") {
                            if !viewModel.routineName.isEmpty {
                                viewModel.createRoutine()
                                dismiss()
                            } else {
                                showingSaveAlert = true
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                    
                    Button("Add Stretches") {
                        showingStretchBank = true
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding()
            }
            .navigationTitle("Create Routine")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingStretchBank) {
                StretchBankForBuilderView(viewModel: viewModel)
            }
            .alert("Routine Name Required", isPresented: $showingSaveAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please enter a name for your routine before saving.")
            }
            .onDisappear {
                // Reset the builder state when leaving the page
                viewModel.currentRoutineBuilder = []
                viewModel.routineName = ""
            }
        }
    }
}

struct RoutineSummaryView: View {
    @ObservedObject var viewModel: StretchViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("\(viewModel.currentRoutineBuilder.count) stretches")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(viewModel.formatDuration(viewModel.routineBuilderTotalDuration))
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Spacer()
            
            if viewModel.currentRoutineBuilder.contains(where: { $0.stretch.isBilateral }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.caption)
                    Text("Includes bilateral stretches")
                        .font(.caption)
                }
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct EmptyRoutineView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "plus.circle.dashed")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Stretches Added")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("Tap 'Add Stretches' to start building your routine")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct RoutineStretchRowView: View {
    let routineStretch: RoutineStretch
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Order indicator
            Text("\(routineStretch.order + 1)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color.blue))
            
            // Stretch info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(routineStretch.stretch.name)
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    if routineStretch.stretch.isBilateral {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .help("Both sides")
                    }
                }
                
                Text(routineStretch.stretch.instructions)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text("\(Int(routineStretch.totalDuration))s")
                        .font(.caption2)
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Remove button
            Button(action: onRemove) {
                Image(systemName: "minus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 4)
    }
}

struct StretchBankForBuilderView: View {
    @ObservedObject var viewModel: StretchViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var filteredStretches: [Stretch] {
        if searchText.isEmpty {
            return viewModel.stretchBank.stretches
        } else {
            return viewModel.stretchBank.searchStretches(query: searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                List(filteredStretches, id: \.id) { stretch in
                    StretchBankRowForBuilder(
                        stretch: stretch,
                        viewModel: viewModel,
                        isAdded: viewModel.currentRoutineBuilder.contains(where: { $0.stretch.id == stretch.id })
                    )
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Add Stretches")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StretchBankRowForBuilder: View {
    let stretch: Stretch
    @ObservedObject var viewModel: StretchViewModel
    let isAdded: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Placeholder for stretch image
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "figure.flexibility")
                        .font(.system(size: 24))
                        .foregroundColor(.blue)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(stretch.name)
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    if stretch.isBilateral {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .help("Both sides")
                    }
                }
                
                Text(stretch.instructions)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text("\(Int(stretch.duration))s")
                        .font(.caption2)
                }
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isAdded {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            } else {
                Button(action: {
                    viewModel.addToRoutine(stretch)
                }) {
                    Image(systemName: "plus.circle")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.vertical, 4)
        .opacity(isAdded ? 0.6 : 1.0)
    }
}

#Preview {
    RoutineBuilderView(viewModel: StretchViewModel())
}
