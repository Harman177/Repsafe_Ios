//
//  WorkoutPlan.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 10/12/26.
//

import Foundation

struct WorkoutPlan: Identifiable, Equatable, Sendable {
    enum Category: String, CaseIterable, Identifiable, Codable, Sendable {
        case fullBody = "Full Body"
        case upperBody = "Upper Body"
        case lowerBody = "Lower Body"
        case mobility = "Mobility"
        case core = "Core"

        var id: String { rawValue }
    }

    let id: UUID
    let title: String
    let summary: String
    let category: Category
    let estimatedMinutes: Int
    let exercises: [WorkoutExercise]

    init(
        id: UUID = UUID(),
        title: String,
        summary: String,
        category: Category,
        estimatedMinutes: Int,
        exercises: [WorkoutExercise]
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.category = category
        self.estimatedMinutes = estimatedMinutes
        self.exercises = exercises
    }

    /// Converts this static library blueprint into a user-owned, trackable Workout session.
    func makeWorkout(for userID: UUID, on date: Date = .now) -> Workout {
        Workout(
            id: UUID(),
            userID: userID,
            scheduledDate: date,
            title: title,
            exercises: exercises.map {
                WorkoutExercise(
                            id: UUID(),
                            exerciseID: $0.exerciseID,
                            sets: $0.sets,
                            reps: $0.reps,
                            restSeconds: $0.restSeconds
                        )
                    }
        )
    }
}
