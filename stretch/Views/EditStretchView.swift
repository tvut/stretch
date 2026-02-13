//
//  EditStretchView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct EditStretchView: View {
    @ObservedObject var viewModel: StretchViewModel
    let stretch: Stretch
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var duration: Double
    @State private var instructions: String
    @State private var isBilateral: Bool
    @State private var category: BodyCategory
    @State private var mediaType: MediaType
    @State private var showingSaveAlert = false
    @State private var showingDeleteAlert = false
    
    init(viewModel: StretchViewModel, stretch: Stretch) {
        self.viewModel = viewModel
        self.stretch = stretch
        
        self._name = State(initialValue: stretch.name)
        self._duration = State(initialValue: stretch.duration)
        self._instructions = State(initialValue: stretch.instructions)
        self._isBilateral = State(initialValue: stretch.isBilateral)
        self._category = State(initialValue: stretch.category)
        self._mediaType = State(initialValue: stretch.mediaType)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Basic Information
                Section("Basic Information") {
                    TextField("Stretch Name", text: $name)
                    
                    VStack(alignment: .leading) {
                        Text("Duration: \(Int(duration)) seconds")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Slider(value: $duration, in: 5...300, step: 5)
                    }
                    
                    Picker("Category", selection: $category) {
                        ForEach(BodyCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    
                    Toggle("Both Sides", isOn: $isBilateral)
                        .help("Perform this stretch on both left and right sides")
                }
                
                // Instructions
                Section("Instructions") {
                    TextField("How to perform this stretch...", text: $instructions, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Media
                Section("Media") {
                    MediaSelectionView(mediaType: $mediaType, stretchId: stretch.id)
                }
                
                // Preview
                if !name.isEmpty {
                    Section("Preview") {
                        StretchPreviewRow(
                            stretch: Stretch(
                                name: name,
                                duration: duration,
                                mediaType: mediaType,
                                isBilateral: isBilateral,
                                instructions: instructions,
                                category: category
                            )
                        )
                    }
                }
                
                // Danger Zone
                Section("Danger Zone") {
                    Button("Delete Stretch", role: .destructive) {
                        showingDeleteAlert = true
                    }
                }
            }
            .navigationTitle("Edit Stretch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveStretch()
                    }
                    .disabled(name.isEmpty || instructions.isEmpty)
                }
            }
            .alert("Error", isPresented: $showingSaveAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please fill in all required fields.")
            }
            .alert("Delete Stretch", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    deleteStretch()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to delete '\(stretch.name)'? This action cannot be undone.")
            }
        }
    }
    
    private func saveStretch() {
        guard !name.isEmpty, !instructions.isEmpty else {
            showingSaveAlert = true
            return
        }
        
        var updatedStretch = stretch
        updatedStretch.name = name
        updatedStretch.duration = duration
        updatedStretch.instructions = instructions
        updatedStretch.isBilateral = isBilateral
        updatedStretch.category = category
        updatedStretch.mediaType = mediaType
        
        viewModel.stretchBank.updateStretch(updatedStretch)
        dismiss()
    }
    
    private func deleteStretch() {
        viewModel.stretchBank.deleteStretch(stretch)
        dismiss()
    }
}

#Preview {
    let sampleStretch = Stretch.sampleStretches[0]
    return EditStretchView(viewModel: StretchViewModel(), stretch: sampleStretch)
}
