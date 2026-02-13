//
//  EditRoutineView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct EditRoutineView: View {
    @ObservedObject var viewModel: StretchViewModel
    let routine: StretchRoutine
    @State private var showingStretchBank = false
    @State private var showingSaveAlert = false
    @Environment(\.dismiss) private var dismiss
    
    init(viewModel: StretchViewModel, routine: StretchRoutine) {
        self.viewModel = viewModel
        self.routine = routine
    }
    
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
                }
                
                Spacer()
                
                // Add Stretches Button
                Button {
                    showingStretchBank = true
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add Stretches")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Edit Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        // Reset the builder state
                        viewModel.currentRoutineBuilder = []
                        viewModel.routineName = ""
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveRoutine()
                    }
                    .disabled(viewModel.routineName.isEmpty || viewModel.currentRoutineBuilder.isEmpty)
                }
            }
            .alert("Error", isPresented: $showingSaveAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please enter a routine name and add at least one stretch.")
            }
            .sheet(isPresented: $showingStretchBank) {
                StretchBankForBuilderView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadRoutineForEditing(routine)
            }
        }
    }
    
    private func saveRoutine() {
        guard !viewModel.routineName.isEmpty, !viewModel.currentRoutineBuilder.isEmpty else {
            showingSaveAlert = true
            return
        }
        
        viewModel.editRoutine(routine, newName: viewModel.routineName, stretches: viewModel.currentRoutineBuilder)
        
        // Reset builder state
        viewModel.currentRoutineBuilder = []
        viewModel.routineName = ""
        
        dismiss()
    }
}

#Preview {
    let sampleRoutine = StretchRoutine(
        name: "Morning Stretch",
        stretches: [
            RoutineStretch(stretch: Stretch.sampleStretches[0], order: 0),
            RoutineStretch(stretch: Stretch.sampleStretches[1], order: 1)
        ]
    )
    
    return EditRoutineView(viewModel: StretchViewModel(), routine: sampleRoutine)
}
