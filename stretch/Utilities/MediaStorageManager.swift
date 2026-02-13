//
//  MediaStorageManager.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation
import UIKit

class MediaStorageManager {
    static let shared = MediaStorageManager()
    
    private let documentsDirectory: URL
    private let imagesDirectory: URL
    private let videosDirectory: URL
    
    private init() {
        documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        // Create subdirectories
        imagesDirectory = documentsDirectory.appendingPathComponent("Images")
        videosDirectory = documentsDirectory.appendingPathComponent("Videos")
        
        createDirectoryIfNeeded(at: imagesDirectory)
        createDirectoryIfNeeded(at: videosDirectory)
    }
    
    private func createDirectoryIfNeeded(at url: URL) {
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
    
    // MARK: - Image Storage
    
    func saveImage(_ image: UIImage, stretchId: UUID) -> String? {
        let fileName = "\(stretchId.uuidString).jpg"
        let fileURL = imagesDirectory.appendingPathComponent(fileName)
        
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        do {
            try data.write(to: fileURL)
            return fileURL.path
        } catch {
            print("Failed to save image: \(error)")
            return nil
        }
    }
    
    func loadImage(from path: String) -> UIImage? {
        return UIImage(contentsOfFile: path)
    }
    
    func deleteImage(at path: String) {
        try? FileManager.default.removeItem(atPath: path)
    }
    
    // MARK: - Video Storage
    
    func saveVideo(from url: URL, stretchId: UUID) -> String? {
        let fileName = "\(stretchId.uuidString).mov"
        let fileURL = videosDirectory.appendingPathComponent(fileName)
        
        do {
            try FileManager.default.copyItem(at: url, to: fileURL)
            return fileURL.path
        } catch {
            print("Failed to save video: \(error)")
            return nil
        }
    }
    
    func loadVideoURL(from path: String) -> URL? {
        return URL(fileURLWithPath: path)
    }
    
    func deleteVideo(at path: String) {
        try? FileManager.default.removeItem(atPath: path)
    }
    
    // MARK: - Media Cleanup
    
    func deleteMediaForStretch(id: UUID, mediaType: MediaType) {
        switch mediaType {
        case .image(let path):
            deleteImage(at: path)
        case .video(let path):
            deleteVideo(at: path)
        case .none:
            break
        }
    }
    
    // MARK: - Utility
    
    func getMediaSize(for path: String) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: path)
            return attributes[.size] as? Int64
        } catch {
            return nil
        }
    }
    
    func getTotalMediaSize() -> Int64 {
        var totalSize: Int64 = 0
        
        // Calculate images size
        if let enumerator = FileManager.default.enumerator(at: imagesDirectory, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let fileURL as URL in enumerator {
                if let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
                   let size = resourceValues.fileSize {
                    totalSize += Int64(size)
                }
            }
        }
        
        // Calculate videos size
        if let enumerator = FileManager.default.enumerator(at: videosDirectory, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let fileURL as URL in enumerator {
                if let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
                   let size = resourceValues.fileSize {
                    totalSize += Int64(size)
                }
            }
        }
        
        return totalSize
    }
}
