//
//  PlayerView.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import SwiftUI
import AVKit

struct PlayerView: View {
    let routine: StretchRoutine
    @StateObject private var viewModel: PlayerViewModel
    @ObservedObject var stretchViewModel: StretchViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(routine: StretchRoutine, stretchViewModel: StretchViewModel) {
        self.routine = routine
        self.stretchViewModel = stretchViewModel
        self._viewModel = StateObject(wrappedValue: PlayerViewModel(routine: routine, stretchViewModel: stretchViewModel))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress Bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Stretch \(viewModel.currentStretchIndex + 1) of \(routine.stretches.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(viewModel.formatProgress(viewModel.routineProgress))%")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                    
                    ProgressView(value: viewModel.routineProgress)
                        .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                }
                .padding()
                
                if viewModel.routineComplete {
                    RoutineCompleteView(viewModel: viewModel, routine: routine)
                } else if let currentStretch = viewModel.currentStretch {
                    ActiveStretchView(
                        routineStretch: currentStretch,
                        currentSide: viewModel.currentSide,
                        timeRemaining: viewModel.currentTimeRemaining,
                        progress: viewModel.progress
                    )
                }
                
                Spacer()
                
                // Controls
                PlayerControlsView(viewModel: viewModel)
                    .padding()
            }
            .navigationTitle(routine.name)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if !viewModel.isPlaying {
                    viewModel.startRoutine()
                }
            }
        }
    }
}

struct ActiveStretchView: View {
    let routineStretch: RoutineStretch
    let currentSide: PlayerViewModel.StretchSide
    let timeRemaining: TimeInterval
    let progress: Double
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Stretch Media Display
                VStack(spacing: 12) {
                    switch routineStretch.stretch.mediaType {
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
                                .onAppear {
                                    // Enable looping for videos
                                    NotificationCenter.default.addObserver(
                                        forName: .AVPlayerItemDidPlayToEndTime,
                                        object: AVPlayer(url: videoURL).currentItem,
                                        queue: .main
                                    ) { _ in
                                        AVPlayer(url: videoURL).seek(to: .zero)
                                        AVPlayer(url: videoURL).play()
                                    }
                                }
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
                        Text(routineStretch.stretch.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        if routineStretch.stretch.isBilateral {
                            Image(systemName: "arrow.left.arrow.right")
                                .font(.title3)
                                .foregroundColor(.blue)
                                .help("Both sides")
                        }
                    }
                    
                    // Timer and Side Information
                    HStack(spacing: 20) {
                        // Timer Circle
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .stroke(Color(.systemGray5), lineWidth: 8)
                                    .frame(width: 120, height: 120)
                                
                                Circle()
                                    .trim(from: 0, to: progress)
                                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                    .frame(width: 120, height: 120)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.linear(duration: 0.1), value: progress)
                                
                                Text(formatTime(timeRemaining))
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .monospacedDigit()
                            }
                            
                            Text("Time Remaining")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        // Side Information
                        if !currentSide.displayName.isEmpty {
                            VStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: 100, height: 100)
                                    .overlay(
                                        VStack(spacing: 4) {
                                            Image(systemName: currentSide == .left ? "arrow.left" : "arrow.right")
                                                .font(.system(size: 30))
                                                .foregroundColor(.blue)
                                            Text(currentSide.displayName)
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.blue)
                                        }
                                    )
                                
                                Text("Current Side")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } else {
                            // Single side indicator
                            VStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.green.opacity(0.1))
                                    .frame(width: 100, height: 100)
                                    .overlay(
                                        VStack(spacing: 4) {
                                            Image(systemName: "figure.flexibility")
                                                .font(.system(size: 30))
                                                .foregroundColor(.green)
                                            Text("Single")
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.green)
                                        }
                                    )
                                
                                Text("Stretch Type")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Instructions")
                            .font(.headline)
                        Text(routineStretch.stretch.instructions)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // Bilateral Note
                    if routineStretch.stretch.isBilateral && currentSide == .left {
                        HStack {
                            Image(systemName: "info.circle")
                                .foregroundColor(.blue)
                            Text("Complete left side, then we'll switch to the right side.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct PlayerControlsView: View {
    @ObservedObject var viewModel: PlayerViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            // Playback Controls
            HStack(spacing: 24) {
                // Previous
                Button(action: {
                    viewModel.skipToPreviousStretch()
                }) {
                    Image(systemName: "backward.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .disabled(viewModel.currentStretchIndex == 0)
                
                // Play/Pause
                Button(action: {
                    if !viewModel.isPlaying {
                        viewModel.startRoutine()
                    } else if viewModel.isPaused {
                        viewModel.resumeRoutine()
                    } else {
                        viewModel.pauseRoutine()
                    }
                }) {
                    Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Circle().fill(Color.blue))
                }
                
                // Next
                Button(action: {
                    viewModel.skipToNextStretch()
                }) {
                    Image(systemName: "forward.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .disabled(viewModel.currentStretchIndex >= viewModel.routine.stretches.count - 1)
            }
        }
    }
}

struct RoutineCompleteView: View {
    @ObservedObject var viewModel: PlayerViewModel
    let routine: StretchRoutine
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Success Icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            // Completion Message
            VStack(spacing: 8) {
                Text("Routine Complete!")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Great job completing '\(routine.name)'")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                Text("Total time: \(viewModel.formatTime(routine.totalDuration))")
                    .font(.headline)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: 12) {
                Button("Play Again") {
                    viewModel.startRoutine()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .padding()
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
    
    return PlayerView(routine: sampleRoutine, stretchViewModel: StretchViewModel())
}
