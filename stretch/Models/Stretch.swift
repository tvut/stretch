//
//  Stretch.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation

enum MediaType: Codable, Equatable {
    case none
    case image(String) // file path
    case video(String) // file path
}

enum BodyCategory: String, CaseIterable, Codable {
    case lowerBody = "Lower Body"
    case upperBody = "Upper Body"
    case core = "Core"
    case fullBody = "Full Body"
}

struct Stretch: Identifiable, Codable {
    var id = UUID()
    var name: String
    var duration: TimeInterval // in seconds
    var mediaType: MediaType
    var isBilateral: Bool // needs to be done on both sides
    var instructions: String
    var category: BodyCategory
    
    static let sampleStretches: [Stretch] = [
        Stretch(
            name: "Hamstring Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Sit on the floor with one leg extended. Reach forward towards your toes.",
            category: .lowerBody
        ),
        Stretch(
            name: "Quad Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Stand and pull one heel towards your glute, keeping knees together.",
            category: .lowerBody
        ),
        Stretch(
            name: "Hip Flexor Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Kneel on one knee with the other foot forward. Push hips forward.",
            category: .lowerBody
        ),
        Stretch(
            name: "Calf Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Stand facing a wall, step one foot back and press heel into floor.",
            category: .lowerBody
        ),
        Stretch(
            name: "Shoulder Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Bring one arm across your chest and pull gently with the other arm.",
            category: .upperBody
        ),
        Stretch(
            name: "Triceps Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Reach one arm overhead, bend elbow, and pull gently with other hand.",
            category: .upperBody
        ),
        Stretch(
            name: "Chest Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: false,
            instructions: "Clasp hands behind your back and straighten arms, opening chest.",
            category: .upperBody
        ),
        Stretch(
            name: "Lower Back Twist",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Lie on your back, bend one knee, and twist it across your body.",
            category: .core
        ),
        Stretch(
            name: "Neck Stretch",
            duration: 20,
            mediaType: .none,
            isBilateral: true,
            instructions: "Gently tilt your head to one side, bringing ear towards shoulder.",
            category: .upperBody
        ),
        Stretch(
            name: "Butterfly Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: false,
            instructions: "Sit with soles of feet together, press knees down towards floor.",
            category: .lowerBody
        ),
        Stretch(
            name: "Figure-4 Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: true,
            instructions: "Lie on your back, cross one ankle over opposite knee, and pull towards you.",
            category: .lowerBody
        ),
        Stretch(
            name: "Child's Pose",
            duration: 30,
            mediaType: .none,
            isBilateral: false,
            instructions: "Kneel on floor, sit back on heels, and fold forward with arms extended.",
            category: .fullBody
        ),
        Stretch(
            name: "Cat-Cow Stretch",
            duration: 30,
            mediaType: .none,
            isBilateral: false,
            instructions: "On hands and knees, alternate between arching and rounding your back.",
            category: .core
        ),
        Stretch(
            name: "Side Bend",
            duration: 20,
            mediaType: .none,
            isBilateral: true,
            instructions: "Reach one arm overhead and bend to the opposite side.",
            category: .upperBody
        ),
        Stretch(
            name: "Wrist Stretch",
            duration: 20,
            mediaType: .none,
            isBilateral: true,
            instructions: "Extend one arm, palm up, and gently pull fingers back with other hand.",
            category: .upperBody
        )
    ]
}
