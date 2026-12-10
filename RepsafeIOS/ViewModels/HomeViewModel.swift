import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {

    // What the main card on Home Screen should show
    enum TodayState {
        case workout(Workout)
        case done(Workout)
        case rest
        case blockedForBP(BPReading)
    }

    // Everything the Home Screen needs to draw itself
    struct Content {
        let greeting: String
        let userName: String
        var today: TodayState
        let showCompleteProfileBanner: Bool
        let bpPromptMessage: String?
        let canStartWorkout: Bool
    }

    private(set) var content: Content?
    private let exerciseLookup: [String: Exercise]

    init(exercises: [Exercise] = []) {
        self.exerciseLookup = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
    }

    // Looks up the exercise name (e.g. "chair-squat" -> "Chair-Assisted Squat")
    func exerciseDetails(for exerciseID: String) -> Exercise? {
        exerciseLookup[exerciseID]
    }

    // ONE simple function: Give it a User, a BP reading (if any), and a Workout (if any)
    func updateScreen(user: User, latestBP: BPReading?, workout: Workout?, on date: Date = .now) {
        let skippedDetails = (user.hypertensionStatus == nil || user.goals.isEmpty)
        let todayState: TodayState = workout.map { .workout($0) } ?? .rest

        self.content = Content(
            greeting: makeGreeting(for: date),
            userName: user.name.isEmpty ? "Friend" : user.name,
            today: todayState,
            showCompleteProfileBanner: skippedDetails,
            bpPromptMessage: nil,
            canStartWorkout: true
        )
    }

    private func makeGreeting(for date: Date) -> String {
        switch Calendar.current.component(.hour, from: date) {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }
}

