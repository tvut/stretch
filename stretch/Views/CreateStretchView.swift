//
//  CreateStretchView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI

struct CreateStretchView: View {
    @ObservedObject var viewModel: StretchViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var duration: Double = 30
    @State private var instructions: String = ""
    @State private var isBilateral: Bool = false
    @State private var category: BodyCategory = .lowerBody
    @State private var mediaType: MediaType = .none
    @State private var showingSaveAlert = false
    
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
                    MediaSelectionView(mediaType: $mediaType, stretchId: UUID()) // New stretch gets new ID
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
            }
            .navigationTitle("Create Stretch")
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
        }
    }
    
    private func saveStretch() {
        guard !name.isEmpty, !instructions.isEmpty else {
            showingSaveAlert = true
            return
        }
        
        let newStretch = Stretch(
            name: name,
            duration: duration,
            mediaType: mediaType,
            isBilateral: isBilateral,
            instructions: instructions,
            category: category
        )
        
        viewModel.stretchBank.addStretch(newStretch)
        dismiss()
    }
}

struct StretchPreviewRow: View {
    let stretch: Stretch
    
    var body: some View {
        HStack(spacing: 12) {
            // Media preview
            switch stretch.mediaType {
            case .none:
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "figure.flexibility")
                            .font(.system(size: 24))
                            .foregroundColor(.blue)
                    )
                
            case .image(let path):
                if let image = MediaStorageManager.shared.loadImage(from: path) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipped()
                        .cornerRadius(8)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                        )
                }
                
            case .video(let path):
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 60, height: 60)
                    .overlay(
                        VStack(spacing: 4) {
                            Image(systemName: "video")
                                .font(.system(size: 20))
                                .foregroundColor(.gray)
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.blue)
                        }
                    )
            }
            
            // Stretch info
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
                
                Text(stretch.category.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                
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
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    CreateStretchView(viewModel: StretchViewModel())
}
