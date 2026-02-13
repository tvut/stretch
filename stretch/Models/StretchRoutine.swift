//
//  StretchRoutine.swift
//  stretch
//
//  Created by Tristan Stevens on 2/12/26.
//

import Foundation

struct StretchRoutine: Identifiable, Codable {
    let id = UUID()
    var name: String
    var stretches: [RoutineStretch]
    let createdAt: Date
    
    var totalDuration: TimeInterval {
        stretches.reduce(0) { total, routineStretch in
            total + routineStretch.totalDuration
        }
    }
    
    init(name: String, stretches: [RoutineStretch]) {
        self.name = name
        self.stretches = stretches
        self.createdAt = Date()
    }
}

struct RoutineStretch: Identifiable, Codable {
    let id = UUID()
    let stretch: Stretch
    let order: Int
    
    var totalDuration: TimeInterval {
        stretch.isBilateral ? stretch.duration * 2 : stretch.duration
    }
}
