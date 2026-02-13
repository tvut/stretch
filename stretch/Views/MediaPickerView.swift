//
//  MediaPickerView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI
import PhotosUI
import AVKit

struct MediaPickerView: UIViewControllerRepresentable {
    @Binding var selectedMediaType: MediaType
    @Binding var selectedImage: UIImage?
    @Binding var selectedVideoURL: URL?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true // Enables cropping for images
        picker.sourceType = .photoLibrary // Default to photo library
        
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: MediaPickerView
        
        init(_ parent: MediaPickerView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            
            if let image = info[.editedImage] as? UIImage {
                // User selected and edited an image
                parent.selectedImage = image
                parent.selectedVideoURL = nil
                parent.selectedMediaType = .image("") // Will be updated when saving
            } else if let originalImage = info[.originalImage] as? UIImage {
                // User selected an image without editing
                parent.selectedImage = originalImage
                parent.selectedVideoURL = nil
                parent.selectedMediaType = .image("") // Will be updated when saving
            } else if let videoURL = info[.mediaURL] as? URL {
                // User selected a video
                parent.selectedVideoURL = videoURL
                parent.selectedImage = nil
                parent.selectedMediaType = .video("") // Will be updated when saving
            }
            
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Camera Picker View

struct CameraPickerView: UIViewControllerRepresentable {
    @Binding var selectedMediaType: MediaType
    @Binding var selectedImage: UIImage?
    @Binding var selectedVideoURL: URL?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true // Enables cropping for images
        picker.sourceType = .camera // Camera source
        
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPickerView
        
        init(_ parent: CameraPickerView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            
            if let image = info[.editedImage] as? UIImage {
                // User took and edited a photo
                parent.selectedImage = image
                parent.selectedVideoURL = nil
                parent.selectedMediaType = .image("") // Will be updated when saving
            } else if let originalImage = info[.originalImage] as? UIImage {
                // User took a photo without editing
                parent.selectedImage = originalImage
                parent.selectedVideoURL = nil
                parent.selectedMediaType = .image("") // Will be updated when saving
            } else if let videoURL = info[.mediaURL] as? URL {
                // User recorded a video
                parent.selectedVideoURL = videoURL
                parent.selectedImage = nil
                parent.selectedMediaType = .video("") // Will be updated when saving
            }
            
            picker.dismiss(animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

// MARK: - Media Selection View

struct MediaSelectionView: View {
    @Binding var mediaType: MediaType
    let stretchId: UUID // Add stretchId parameter
    @State private var selectedImage: UIImage?
    @State private var selectedVideoURL: URL?
    @State private var showingImagePicker = false
    @State private var showingCameraPicker = false
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Media")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Current Media Display
            VStack(spacing: 12) {
                switch mediaType {
                case .none:
                    MediaPlaceholderView()
                    
                case .image(let path):
                    if let image = MediaStorageManager.shared.loadImage(from: path) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 150)
                            .clipped()
                            .cornerRadius(8)
                    } else {
                        MediaPlaceholderView()
                    }
                    
                case .video(let path):
                    if let videoURL = MediaStorageManager.shared.loadVideoURL(from: path) {
                        VideoPlayer(player: AVPlayer(url: videoURL))
                            .frame(height: 150)
                            .clipped()
                            .cornerRadius(8)
                    } else {
                        MediaPlaceholderView()
                    }
                }
                
                // Media Actions
                HStack(spacing: 12) {
                    Button("Photo Library") {
                        showingImagePicker = true
                    }
                    .buttonStyle(.bordered)
                    
                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        Button("Take Photo") {
                            showingCameraPicker = true
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    if mediaType != .none {
                        Button("Remove") {
                            removeMedia()
                        }
                        .buttonStyle(.bordered)
                        .foregroundColor(.red)
                    }
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            MediaPickerView(
                selectedMediaType: $mediaType,
                selectedImage: $selectedImage,
                selectedVideoURL: $selectedVideoURL
            )
        }
        .sheet(isPresented: $showingCameraPicker) {
            CameraPickerView(
                selectedMediaType: $mediaType,
                selectedImage: $selectedImage,
                selectedVideoURL: $selectedVideoURL
            )
        }
        .onChange(of: selectedImage) { newImage in
            if let image = newImage {
                // Clean up existing media first
                MediaStorageManager.shared.deleteMediaForStretch(id: stretchId, mediaType: mediaType)
                
                // Save the image and update the media type
                if let path = MediaStorageManager.shared.saveImage(image, stretchId: stretchId) {
                    mediaType = .image(path)
                }
            }
        }
        .onChange(of: selectedVideoURL) { newURL in
            if let url = newURL {
                // Clean up existing media first
                MediaStorageManager.shared.deleteMediaForStretch(id: stretchId, mediaType: mediaType)
                
                // Save the video and update the media type
                if let path = MediaStorageManager.shared.saveVideo(from: url, stretchId: stretchId) {
                    mediaType = .video(path)
                }
            }
        }
    }
    
    private func removeMedia() {
        // Clean up existing media
        MediaStorageManager.shared.deleteMediaForStretch(id: stretchId, mediaType: mediaType)
        mediaType = .none
        selectedImage = nil
        selectedVideoURL = nil
    }
}

struct MediaPlaceholderView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(.systemGray6))
            .frame(height: 150)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "photo")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("No media selected")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            )
    }
}

#Preview {
    @State var mediaType: MediaType = .none
    
    return VStack {
        MediaSelectionView(mediaType: $mediaType, stretchId: UUID())
        Spacer()
    }
    .padding()
}
