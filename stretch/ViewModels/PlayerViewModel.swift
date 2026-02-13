//
//  PlayerViewModel.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation
import Combine

class PlayerViewModel: ObservableObject {
    @Published var routine: StretchRoutine
    @Published var currentStretchIndex: Int = 0
    @Published var currentTimeRemaining: TimeInterval = 0
    @Published var isPlaying: Bool = false
    @Published var isPaused: Bool = false
    @Published var currentSide: StretchSide = .left
    @Published var routineComplete: Bool = false
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private let stretchViewModel: StretchViewModel
    
    enum StretchSide {
        case left
        case right
        case single
        
        var displayName: String {
            switch self {
            case .left: return "Left Side"
            case .right: return "Right Side"
            case .single: return ""
            }
        }
    }
    
    init(routine: StretchRoutine, stretchViewModel: StretchViewModel) {
        self.routine = routine
        self.stretchViewModel = stretchViewModel
        self.currentTimeRemaining = currentStretchDuration
    }
    
    // MARK: - Computed Properties
    
    var currentStretch: RoutineStretch? {
        guard currentStretchIndex < routine.stretches.count else { return nil }
        return routine.stretches[currentStretchIndex]
    }
    
    var currentStretchDuration: TimeInterval {
        guard let stretch = currentStretch else { return 0 }
        return stretch.stretch.duration
    }
    
    var progress: Double {
        guard currentStretch != nil else { return 1.0 }
        let totalDuration = currentStretchDuration
        return (totalDuration - currentTimeRemaining) / totalDuration
    }
    
    var routineProgress: Double {
        guard routine.stretches.count > 0 else { return 1.0 }
        return Double(currentStretchIndex) / Double(routine.stretches.count)
    }
    
    // MARK: - Timer Controls
    
    func startRoutine() {
        // Set this as the last played routine
        stretchViewModel.setLastPlayedRoutine(routine)
        
        isPlaying = true
        isPaused = false
        routineComplete = false
        currentStretchIndex = 0
        currentTimeRemaining = currentStretchDuration
        setupSideForCurrentStretch()
        startTimer()
    }
    
    func pauseRoutine() {
        isPaused = true
        stopTimer()
    }
    
    func resumeRoutine() {
        isPaused = false
        startTimer()
    }
    
    func stopRoutine() {
        isPlaying = false
        isPaused = false
        stopTimer()
        currentStretchIndex = 0
        currentTimeRemaining = currentStretchDuration
        routineComplete = false
    }
    
    func skipToNextStretch() {
        moveToNextStretch()
    }
    
    func skipToPreviousStretch() {
        if currentStretchIndex > 0 {
            currentStretchIndex -= 1
            currentTimeRemaining = currentStretchDuration
            setupSideForCurrentStretch()
        }
    }
    
    // MARK: - Private Methods
    
    private func startTimer() {
        stopTimer()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateTimer()
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateTimer() {
        currentTimeRemaining -= 0.1
        
        if currentTimeRemaining <= 0 {
            handleStretchComplete()
        }
    }
    
    private func handleStretchComplete() {
        if currentSide == .left && currentStretch?.stretch.isBilateral == true {
            // Switch to right side for bilateral stretches
            currentSide = .right
            currentTimeRemaining = currentStretchDuration
        } else {
            // Move to next stretch
            moveToNextStretch()
        }
    }
    
    private func moveToNextStretch() {
        if currentStretchIndex < routine.stretches.count - 1 {
            currentStretchIndex += 1
            currentTimeRemaining = currentStretchDuration
            setupSideForCurrentStretch()
        } else {
            // Routine complete
            completeRoutine()
        }
    }
    
    private func setupSideForCurrentStretch() {
        guard let stretch = currentStretch else { return }
        
        if stretch.stretch.isBilateral {
            currentSide = .left
        } else {
            currentSide = .single
        }
    }
    
    private func completeRoutine() {
        stopTimer()
        isPlaying = false
        isPaused = false
        routineComplete = true
    }
    
    // MARK: - Formatting
    
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func formatProgress(_ progress: Double) -> Int {
        return Int(progress * 100)
    }
}
