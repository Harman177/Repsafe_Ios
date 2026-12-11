//
//  ExerciseModel.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 10/12/26.
//


import Foundation
//Equipemnts used in these exercises and the available equipments entered by the user will be matched given.
enum Equipment: String, Codable, CaseIterable {
    case sturdyChair, clearWall, gripShoes
}

struct Exercise: Codable, Identifiable {
    let id: String                  // e.g. "chair-squat"
    let name: String                // "Chair-Assisted Squat"
    let cue: String                 // "Exhale as you stand, inhale as you sit."
    let equipment: Set<Equipment>
}
