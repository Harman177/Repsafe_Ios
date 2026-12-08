//
//  UserProfile.swift
//  MyApp
//
//  Created by SUPER CHARGE on 08/12/26.
//
import Foundation

/// The signed-in person. Passwords and OTPs are deliberately absent: they are

struct Account: Identifiable, Codable, Equatable{
    let id: UUID
    var displayName: String
    var phoneNumber: String   // E.164 format
    let createdAt: Date
}

/// Onboarding answers. Questions can be skipped, so `nil` means "not answered",
struct HealthProfile: Codable, Equatable {
    let accountID: UUID //Link the account to its id
    var birthYear: Int?
    var sex: Sex?             // The screen labels this "gender"
    var strengthExperience: StrengthExperience?
    var hypertensionStatus: HypertensionStatus?
    var movementLimitations: MovementLimitations?
    var goals: [FitnessGoal] = []
    //we can select one or more & can only hold specific values
    var preferredDuration: SessionDuration?
    
    func approximateAge(on date: Date) -> Int? {
            guard let birthYear else { return nil }
            return Calendar(identifier: .gregorian).component(.year, from: date) - birthYear
        }

}


enum Sex: String, Codable, CaseIterable {
    case female, male
}

enum StrengthExperience: String, Codable, CaseIterable {
    case neverTrained, restarting, oneToTwoDaysPerWeek, threeOrMoreDaysPerWeek
}

/// Resting values only exist for a "Yes" answer. `nil` there means "I Don't Know".
enum HypertensionStatus: Codable, Equatable {
    case notDiagnosed
    case diagnosed
}

/// Makes the contradiction "No limitations, but knee selected" impossible.
enum MovementLimitations: Codable, Equatable {
    case noLimitations
    case present(Set<BodyArea>)
}

/// PLACEHOLDER: the body-map options could not be read from the screen export.
enum BodyArea: String, Codable, CaseIterable {
    case neck, shoulder, elbow, wrist, lowerBack, hip, knee, ankle
}

enum FitnessGoal: String, Codable, CaseIterable {
    case buildMuscleAndTone, weightLoss, jointComfortAndMobility, everydayStrength
}

enum SessionDuration: Int, Codable, CaseIterable {
    case ten = 10, twenty = 20, thirtyPlus = 30
}
