//
//  StretchBankView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI
import _AVKit_SwiftUI

struct StretchBankView: View {
    @ObservedObject var viewModel: StretchViewModel
    @State private var searchText = ""
    @State private var selectedCategory: BodyCategory? = nil
    @State private var showingCreateStretch = false
    
    var filteredStretches: [Stretch] {
        var stretches = viewModel.stretchBank.stretches
        
        // Filter by category if selected
        if let category = selectedCategory {
            stretches = stretches.filter { $0.category == category }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            stretches = stretches.filter { stretch in
                stretch.name.localizedCaseInsensitiveContains(searchText) ||
                stretch.instructions.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return stretches
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search and Filter Section
                VStack(spacing: 12) {
                    SearchBar(text: $searchText)
                        .padding(.horizontal)
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryChip(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(BodyCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.rawValue,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 8)
                .background(Color(.systemGroupedBackground))
                
                // Stretch List
                List(filteredStretches, id: \.id) { stretch in
                    NavigationLink(destination: StretchDetailView(stretch: stretch, viewModel: viewModel)) {
                        StretchRowView(stretch: stretch, viewModel: viewModel)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button("Edit") {
                            // Will be handled by navigation
                        }
                        .tint(.blue)
                        
                        Button("Delete") {
                            viewModel.stretchBank.deleteStretch(stretch)
                        }
                        .tint(.red)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Stretch Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreateStretch = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateStretch) {
                CreateStretchView(viewModel: viewModel)
            }
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color.blue : Color(.systemGray5))
                )
                .foregroundColor(isSelected ? .white : .primary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search stretches...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct StretchRowView: View {
    let stretch: Stretch
    @ObservedObject var viewModel: StretchViewModel
    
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

struct StretchDetailView: View {
    let stretch: Stretch
    @ObservedObject var viewModel: StretchViewModel
    @State private var showingEditView = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Media Display
                VStack(spacing: 12) {
                    switch stretch.mediaType {
                    case .none:
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.2))
                            .frame(height: 200)
                            .overlay(
                                Image(systemName: "figure.flexibility")
                                    .font(.system(size: 60))
                                    .foregroundColor(.blue)
                            )
                        
                    case .image(let path):
                        if let image = MediaStorageManager.shared.loadImage(from: path) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 200)
                                .clipped()
                                .cornerRadius(12)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 200)
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(.system(size: 60))
                                        .foregroundColor(.gray)
                                )
                        }
                        
                    case .video(let path):
                        if let videoURL = MediaStorageManager.shared.loadVideoURL(from: path) {
                            VideoPlayer(player: AVPlayer(url: videoURL))
                                .frame(height: 200)
                                .clipped()
                                .cornerRadius(12)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 200)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "video")
                                            .font(.system(size: 60))
                                            .foregroundColor(.gray)
                                        Text("Video not available")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                )
                        }
                    }
                }
                
                // Stretch Info
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text(stretch.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        if stretch.isBilateral {
                            Image(systemName: "arrow.left.arrow.right")
                                .font(.title3)
                                .foregroundColor(.blue)
                                .help("Both sides")
                        }
                    }
                    
                    // Category and Duration
                    HStack {
                        Text(stretch.category.rawValue)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        
                        Spacer()
                        
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.blue)
                            Text("Duration: \(Int(stretch.duration)) seconds")
                                .font(.subheadline)
                        }
                    }
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Instructions")
                            .font(.headline)
                        Text(stretch.instructions)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    // Bilateral Note
                    if stretch.isBilateral {
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(.blue)
                            Text("This stretch should be performed on both sides.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .navigationTitle("Stretch Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditView = true
                }
            }
        }
        .sheet(isPresented: $showingEditView) {
            EditStretchView(viewModel: viewModel, stretch: stretch)
        }
    }
}

#Preview {
    StretchBankView(viewModel: StretchViewModel())
}
