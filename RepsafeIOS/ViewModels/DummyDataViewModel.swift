import Foundation

enum DummyData {
    
    // 1. Static Exercise Library (Used by HomeViewModel to look up exercise names)
    static let exercises: [Exercise] = [
        Exercise(
            id: "chair-squat",
            name: "Chair-Assisted Squat",
            cue: "Exhale as you stand up, inhale as you sit down. Never hold your breath.",
            equipment: [.sturdyChair, .gripShoes]
        ),
        Exercise(
            id: "wall-pushup",
            name: "Incline Wall Push-Up",
            cue: "Keep shoulders relaxed and exhale smoothly as you push away from the wall.",
            equipment: [.clearWall, .gripShoes]
        )
    ]
    
    // 2. Scenario 1: User skipped profile details (all optional fields are nil)
    static let scenario1User = User(
        id: UUID(),
        createdAt: .now,
        name: "",
        birthYear: nil,
        sex: nil,
        strengthExperience: nil,
        hypertensionStatus: nil,
        movementLimitations: nil,
        goals: [],
        preferredDuration: nil
    )
    
    // 3. Scenario 1: Dummy Engine generates a light baseline workout
    static func scenario1Workout(on date: Date = .now) -> Workout {
        let items = exercises.map { ex in
            WorkoutExercise(
                id: UUID(),
                exerciseID: ex.id,
                sets: 2,
                reps: 10,
                restSeconds: 90
            )
        }
        
        return Workout(
            id: UUID(),
            userID: scenario1User.id,
            scheduledDate: date,
            title: "Day 1: Safe Baseline Routine",
            exercises: items,
            status: .planned
        )
    }
}

