//
//  StretchBank.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation
import Combine

class StretchBank: ObservableObject {
    @Published var stretches: [Stretch] = []
    
    private let userDefaults = UserDefaults.standard
    private let stretchesKey = "allStretches"
    
    init() {
        loadStretches()
    }
    
    // MARK: - Stretch Management
    
    func addStretch(_ stretch: Stretch) {
        objectWillChange.send()
        stretches.append(stretch)
        saveStretches()
    }
    
    func updateStretch(_ stretch: Stretch) {
        objectWillChange.send()
        if let index = stretches.firstIndex(where: { $0.id == stretch.id }) {
            stretches[index] = stretch
            saveStretches()
        }
    }
    
    func deleteStretch(_ stretch: Stretch) {
        objectWillChange.send()
        // Clean up media files
        MediaStorageManager.shared.deleteMediaForStretch(id: stretch.id, mediaType: stretch.mediaType)
        
        stretches.removeAll { $0.id == stretch.id }
        saveStretches()
    }
    
    func getStretch(by id: UUID) -> Stretch? {
        stretches.first { $0.id == id }
    }
    
    // MARK: - Search and Filter
    
    func searchStretches(query: String) -> [Stretch] {
        guard !query.isEmpty else { return stretches }
        
        return stretches.filter { stretch in
            stretch.name.localizedCaseInsensitiveContains(query) ||
            stretch.instructions.localizedCaseInsensitiveContains(query)
        }
    }
    
    func getStretchesByCategory(_ category: BodyCategory) -> [Stretch] {
        stretches.filter { $0.category == category }
    }
    
    // MARK: - Persistence
    
    private func saveStretches() {
        if let encoded = try? JSONEncoder().encode(stretches) {
            userDefaults.set(encoded, forKey: stretchesKey)
        }
    }
    
    private func loadStretches() {
        if let data = userDefaults.data(forKey: stretchesKey),
           let decoded = try? JSONDecoder().decode([Stretch].self, from: data) {
            stretches = decoded
        } else {
            // Load sample stretches on first launch
            stretches = Stretch.sampleStretches
            saveStretches()
        }
    }
    
    // MARK: - Reset
    
    func resetToDefaults() {
        // Clean up all media files
        for stretch in stretches {
            MediaStorageManager.shared.deleteMediaForStretch(id: stretch.id, mediaType: stretch.mediaType)
        }
        
        stretches = Stretch.sampleStretches
        saveStretches()
    }
}
