//
//  WorkoutGenerator.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 14/12/26.
//


import Foundation

struct WorkoutGenerator: Sendable {
    private let calendar: Calendar
    private let minimumRestSeconds: Int

    init(calendar: Calendar = .current, minimumRestSeconds: Int = 60) {
        self.calendar = calendar
        self.minimumRestSeconds = minimumRestSeconds
    }

    func generate(for user: User, readiness: Readiness, on date: Date) -> Workout? {
        guard readiness.allowsTraining,
              let prescription = prescription(for: readiness.band) else {
            return nil
        }

        // Sunday recovery day
        let weekday = calendar.component(.weekday, from: date)
        if weekday == 1 { return nil }

        let focus = sessionFocus(for: weekday, band: readiness.band)
        let exercises = focus.exerciseIDs.map { exerciseID in
            WorkoutExercise(
                id: UUID(),
                exerciseID: exerciseID,
                sets: prescription.sets,
                reps: prescription.reps,
                restSeconds: max(prescription.restSeconds, minimumRestSeconds)
            )
        }

        return Workout(
            id: UUID(),
            userID: user.id,
            scheduledDate: date,
            title: "\(focus.title) • \(prescription.label)",
            exercises: exercises
        )
    }

    private struct Prescription {
        let label: String
        let sets: Int
        let reps: Int
        let restSeconds: Int
    }

    private func prescription(for band: BPBand?) -> Prescription? {
        switch band {
        case .normal: return Prescription(label: "Full Adapted", sets: 3, reps: 10, restSeconds: 75)
        case .elevated: return Prescription(label: "Capped Intensity", sets: 2, reps: 10, restSeconds: 90)
        case .high: return Prescription(label: "Low-Strain Mode", sets: 2, reps: 8, restSeconds: 105)
        case .crisis: return nil
        case nil: return Prescription(label: "Calibration", sets: 2, reps: 8, restSeconds: 90)
        }
    }

    private struct SessionFocus {
        let title: String
        let exerciseIDs: [String]
    }

    private func sessionFocus(for weekday: Int, band: BPBand?) -> SessionFocus {
        if band == .high {
            return SessionFocus(
                title: "Gentle Mobility & Flow",
                exerciseIDs: ["seated-march", "wall-pushup", "seated-calf-raise", "box-breathing"]
            )
        }

        switch weekday {
        case 2, 5:
            return SessionFocus(
                title: "Lower Body Strength",
                exerciseIDs: ["chair-squat", "glute-bridge", "standing-calf-raise", "wall-sit-light"]
            )
        case 3, 6:
            return SessionFocus(
                title: "Upper Body Control",
                exerciseIDs: ["wall-pushup", "band-row", "seated-bicep-curl", "scapular-squeeze"]
            )
        default:
            return SessionFocus(
                title: "Full Body & Core",
                exerciseIDs: ["chair-squat", "band-row", "bird-dog", "standing-march"]
            )
        }
    }
}
