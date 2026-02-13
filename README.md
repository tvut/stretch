# Stretch App

A comprehensive stretching routine app built with SwiftUI that allows users to create, customize, and play personalized stretching routines.

## Features

### 🏃‍♂️ Routine Management
- **Create Custom Routines**: Build personalized stretching routines with custom durations and order
- **Edit Existing Routines**: Modify routine names, add/remove stretches, and reorder exercises
- **Saved Routines**: Persistent storage of all your custom routines
- **Quick Replay**: Instantly replay your most recently used routine from the home screen

### 🧘‍♀️ Stretch Library
- **Pre-loaded Stretches**: Comes with a comprehensive library of sample stretches
- **Custom Stretches**: Add your own stretches with photos or videos
- **Media Support**: Attach images or videos to stretches for visual guidance
- **Image Cropping**: Built-in photo editing and cropping capabilities
- **Camera Integration**: Take photos directly within the app for stretches

### 📱 User Interface
- **Modern Design**: Clean, intuitive SwiftUI interface
- **Drag & Drop**: Reorder stretches in routines with intuitive drag handles
- **Auto-start Timers**: Routines begin automatically when opened
- **Progress Tracking**: Visual progress bars and timers during workouts
- **Bilateral Support**: Handles stretches that need to be performed on both sides

### 🎯 Categories
Organize stretches by body parts:
- **Lower Body**: Legs, hips, and lower back stretches
- **Upper Body**: Arms, shoulders, and upper back stretches  
- **Core**: Abdominal and oblique stretches
- **Full Body**: Comprehensive full-body stretching routines

## App Structure

### Core Models
- **Stretch**: Individual stretch exercise with name, duration, media, and category
- **StretchRoutine**: Collection of stretches with order and metadata
- **RoutineStretch**: Stretch with position/order information for routines
- **BodyCategory**: Enum for categorizing stretches by body region

### View Controllers
- **HomeView**: Main dashboard with quick access to last played routine
- **StretchBankView**: Browse and manage the stretch library
- **CreateStretchView**: Add new stretches with media support
- **EditStretchView**: Modify existing stretches
- **RoutineBuilderView**: Create new routines with drag-and-drop reordering
- **EditRoutineView**: Edit existing routines
- **SavedRoutinesView**: View and play saved routines
- **PlayerView**: Active routine playback with timer and media display

### ViewModels
- **StretchViewModel**: Main data management and persistence
- **PlayerViewModel**: Routine playback logic and timer management

## Technical Implementation

### Architecture
- **MVVM Pattern**: Model-View-ViewModel architecture for clean separation of concerns
- **ObservableObject**: Reactive data binding with SwiftUI
- **Combine Framework**: Reactive programming for state management

### Data Persistence
- **UserDefaults**: JSON-based storage for routines and stretches
- **Document Directory**: File system storage for images and videos
- **MediaStorageManager**: Handles media file operations and cleanup

### Media Features
- **UIImagePickerController**: Native iOS photo picker integration
- **Image Cropping**: Built-in photo editing capabilities
- **Video Support**: Attach and play videos for stretch guidance
- **File Management**: Automatic cleanup of unused media files

### Timer System
- **Automatic Start**: Routines begin playing immediately when opened
- **Bilateral Handling**: Automatic side switching for two-sided stretches
- **Progress Tracking**: Real-time progress updates and completion detection
- **Video Looping**: Automatic video replay for duration-based stretches

## Getting Started

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0 or later
- Swift 5.9 or later

### Installation
1. Clone this repository
2. Open `stretch.xcodeproj` in Xcode
3. Select your target device or simulator
4. Build and run the project

### Privacy Permissions
The app requires the following permissions (configured in Info.plist):
- **Camera Access**: For taking photos of stretches
- **Photo Library Access**: For selecting existing images
- **Photo Library Additions**: For saving edited photos

## Usage Guide

### Creating a Stretch
1. Navigate to **"Browse Stretches"** from the home screen
2. Tap the **"+"** button to create a new stretch
3. Fill in stretch details:
   - Name and duration
   - Instructions
   - Body part category
   - Bilateral flag (if applicable)
   - Add photo or video media
4. Save the stretch

### Building a Routine
1. Navigate to **"Create Routine"** from the home screen
2. Enter a routine name
3. Tap **"Add Stretches"** to select from your stretch library
4. **Reorder stretches** using drag handles (always enabled)
5. Save your routine when complete

### Playing Routines
1. From **"My Routines"**, tap any routine to start
2. Timer **starts automatically**
3. Follow the visual and timer guidance
4. Use playback controls to pause, skip, or navigate
5. Routine completion shows summary and replay options

### Editing Content
- **Edit Stretches**: Swipe left on any stretch in the stretch bank
- **Edit Routines**: Swipe left on any routine in "My Routines"
- **Reorder**: Use drag handles in routine builder/edit views

## File Structure

```
stretch/
├── Models/
│   ├── Stretch.swift
│   ├── StretchRoutine.swift
│   └── StretchBank.swift
├── ViewModels/
│   ├── StretchViewModel.swift
│   └── PlayerViewModel.swift
├── Views/
│   ├── HomeView.swift
│   ├── StretchBankView.swift
│   ├── CreateStretchView.swift
│   ├── EditStretchView.swift
│   ├── RoutineBuilderView.swift
│   ├── EditRoutineView.swift
│   ├── SavedRoutinesView.swift
│   ├── PlayerView.swift
│   └── MediaPickerView.swift
└── Supporting Files/
    ├── Info.plist
    └── README.md
```

## Contributing

This app is designed as a personal stretching companion. Key areas for potential enhancement:

- **Stretch Analytics**: Track stretching frequency and duration
- **Voice Guidance**: Audio cues for routine transitions
- **Cloud Sync**: Sync routines across devices
- **Community Routines**: Share and download user-created routines
- **Progress Tracking**: Monitor flexibility improvements over time

## License

This project is for personal use and educational purposes.
