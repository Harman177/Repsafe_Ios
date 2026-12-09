//
//  MileStones.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 09/12/26.
//
import Foundation
/// The fixed list of milestones. App content, not saved per user.
enum Milestone: String, Codable, CaseIterable {
    // Habit tab
    case streak3Days, streak1Week, streak1Month
    // Strength tab
    case firstRoutine, moreReps, levelUp

    enum Kind { case habit, strength }

    var kind: Kind {
        switch self {
        case .streak3Days, .streak1Week, .streak1Month: return .habit
        case .firstRoutine, .moreReps, .levelUp:        return .strength
        }
    }
}

/// Saved per user: one record is added when a milestone is earned.
struct AchievedMilestone: Codable, Identifiable {
    let id: UUID
    let userID: UUID
    let milestone: Milestone
    let achievedAt: Date
}
