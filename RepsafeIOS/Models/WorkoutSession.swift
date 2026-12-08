//
//  WorkoutSession.swift
//  MyApp
//
//  Created by SUPER CHARGE on 08/12/26.
//

import Foundation
import Foundation

/// The saved record of one attempt at a plan. Live state (current set, countdown)
/// belongs in the workout ViewModel, not here.
struct WorkoutSession: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let planID: UUID
    let startedAt: Date
    let endedAt: Date
    let activeDuration: TimeInterval
    let plannedExerciseCount: Int
    let completedExerciseCount: Int
    let averageHeartRate: Int?     // nil when no watch data
    let outcome: Outcome
    var feeling: Feeling?          // nil when skipped

    enum Outcome: Codable, Equatable, Sendable {
        case completed
        case endedEarly(reason: EarlyExitReason?)
        case stoppedForHeartRate(peak: Int)
    }

    enum EarlyExitReason: String, Codable, CaseIterable, Sendable {
        case fatiguedOrBreathless, discomfortOrJointPain, shortOnTime, tooIntense
    }

    enum Feeling: String, Codable, CaseIterable, Sendable {
        case tooHard, aBitTired, comfortable
    }
}
