//
//  StretchViewModel.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation
import Combine
import SwiftUI

class StretchViewModel: ObservableObject {
    let stretchBank = StretchBank()
    @Published var savedRoutines: [StretchRoutine] = []
    @Published var currentRoutineBuilder: [RoutineStretch] = []
    @Published var routineName: String = ""
    @Published var lastPlayedRoutine: StretchRoutine?
    
    private var cancellables = Set<AnyCancellable>()
    
    private let userDefaults = UserDefaults.standard
    private let routinesKey = "savedRoutines"
    private let lastPlayedRoutineKey = "lastPlayedRoutine"
    
    init() {
        // Observe changes in the stretch bank
        stretchBank.objectWillChange
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        loadRoutines()
        loadLastPlayedRoutine()
    }
    
    // MARK: - Routine Management
    
    func createRoutine() -> StretchRoutine? {
        guard !routineName.isEmpty, !currentRoutineBuilder.isEmpty else { return nil }
        
        let routine = StretchRoutine(name: routineName, stretches: currentRoutineBuilder)
        savedRoutines.append(routine)
        saveRoutines()
        
        // Reset builder
        currentRoutineBuilder = []
        routineName = ""
        
        return routine
    }
    
    func deleteRoutine(_ routine: StretchRoutine) {
        savedRoutines.removeAll { $0.id == routine.id }
        saveRoutines()
    }
    
    func editRoutine(_ routine: StretchRoutine, newName: String, stretches: [RoutineStretch]) {
        if let index = savedRoutines.firstIndex(where: { $0.id == routine.id }) {
            // Update the existing routine in place
            savedRoutines[index].name = newName
            savedRoutines[index].stretches = stretches
            saveRoutines()
        }
    }
    
    func loadRoutineForEditing(_ routine: StretchRoutine) {
        routineName = routine.name
        currentRoutineBuilder = routine.stretches
    }
    
    func addToRoutine(_ stretch: Stretch) {
        let routineStretch = RoutineStretch(stretch: stretch, order: currentRoutineBuilder.count)
        currentRoutineBuilder.append(routineStretch)
    }
    
    func removeFromRoutine(_ routineStretch: RoutineStretch) {
        currentRoutineBuilder.removeAll { $0.id == routineStretch.id }
        // Update order indices
        for i in 0..<currentRoutineBuilder.count {
            currentRoutineBuilder[i] = RoutineStretch(stretch: currentRoutineBuilder[i].stretch, order: i)
        }
    }
    
    func moveRoutineStretch(from source: IndexSet, to destination: Int) {
        currentRoutineBuilder.move(fromOffsets: source, toOffset: destination)
        // Update order indices
        for i in 0..<currentRoutineBuilder.count {
            currentRoutineBuilder[i] = RoutineStretch(stretch: currentRoutineBuilder[i].stretch, order: i)
        }
    }
    
    // MARK: - Persistence
    
    private func saveRoutines() {
        if let encoded = try? JSONEncoder().encode(savedRoutines) {
            userDefaults.set(encoded, forKey: routinesKey)
        }
    }
    
    private func loadRoutines() {
        if let data = userDefaults.data(forKey: routinesKey),
           let decoded = try? JSONDecoder().decode([StretchRoutine].self, from: data) {
            savedRoutines = decoded
        }
    }
    
    // MARK: - Computed Properties
    
    var routineBuilderTotalDuration: TimeInterval {
        currentRoutineBuilder.reduce(0) { total, routineStretch in
            total + routineStretch.totalDuration
        }
    }
    
    func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    // MARK: - Last Played Routine
    
    func setLastPlayedRoutine(_ routine: StretchRoutine) {
        lastPlayedRoutine = routine
        saveLastPlayedRoutine()
    }
    
    private func saveLastPlayedRoutine() {
        if let routine = lastPlayedRoutine,
           let encoded = try? JSONEncoder().encode(routine) {
            userDefaults.set(encoded, forKey: lastPlayedRoutineKey)
        }
    }
    
    private func loadLastPlayedRoutine() {
        if let data = userDefaults.data(forKey: lastPlayedRoutineKey),
           let decoded = try? JSONDecoder().decode(StretchRoutine.self, from: data) {
            lastPlayedRoutine = decoded
        }
    }
}
