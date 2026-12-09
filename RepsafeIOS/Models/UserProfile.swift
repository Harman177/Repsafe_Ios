//
//  UserProfile.swift
//  MyApp
//
//  Created by SUPER CHARGE on 08/12/26.
//
import Foundation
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




/// Onboarding answers. Questions can be skipped, so `nil` means "not answered",
struct User:Identifiable, Codable, Equatable {
    let id: UUID //Link the account to its id
    let createdAt: Date
    var name: String
    var birthYear: Int?
    var sex: Sex?             // The screen labels this "gender"
    var strengthExperience: StrengthExperience?
    var hypertensionStatus: HypertensionStatus?
    var movementLimitations: MovementLimitations?
    var goals: [FitnessGoal] = []
   // var availableEquipments :[Equipments] = [] Need to add which are available options
    //we can select one or more & can only hold specific values
    var preferredDuration: SessionDuration?
    
    func approximateAge(on date: Date) -> Int? {
            guard let birthYear else { return nil }
            return Calendar(identifier: .gregorian).component(.year, from: date) - birthYear
        }

}

//BP Struct as separate as it changes frequently.
//One resting BP measurement. Many of these belong to one User.
struct BPReading: Codable, Equatable {
    
    let userID: UUID          // which User this belongs to
    let systolic: Int         // upper number, mmHg
    let diastolic: Int        // lower number, mmHg
    let measuredAt: Date      // when the user measured it (user enters)
    let loggedAt: Date        // when it was saved in the app (automatic)

    init(userID: UUID, systolic: Int, diastolic: Int, measuredAt: Date) {
        
        self.userID = userID
        self.systolic = systolic
        self.diastolic = diastolic
        self.measuredAt = measuredAt
        self.loggedAt = Date()
    }
}

