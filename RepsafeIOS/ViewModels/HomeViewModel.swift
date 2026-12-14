//
//  HomeViewModel.swift
//  RepsafeIOS
//

import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {

    struct AdaptationInsight: Equatable, Sendable {
        let title: String
        let reason: String
        let changes: [String]
    }

    struct Content {
        let user: User
        let readiness: Readiness
        let todayWorkout: Workout?
        let adaptationInsight: AdaptationInsight?
        let roomSetup: [String]
        let dailyTip: DailyTip
        let week: [WeekDay]
        let streak: Int
    }

    private(set) var state: LoadState<Content> = .idle
    private(set) var watchStatus: WatchStatus = .notConnected
    private(set) var liveHeartRate: Int?
    private(set) var watchError: String?

    private let userRepo: any UserRepository
    private let readinessService: ReadinessService
    private let workoutRepo: any WorkoutRepository
    private let watchService: any WatchService
    private let generator: WorkoutGenerator
    private let calculator: ProgressCalculator
    private let calendar: Calendar

    init(
        userRepo: any UserRepository,
        readinessService: ReadinessService,
        workoutRepo: any WorkoutRepository,
        watchService: any WatchService,
        generator: WorkoutGenerator? = nil,
        calculator: ProgressCalculator? = nil,
        calendar: Calendar = .current
    ) {
        self.userRepo = userRepo
        self.readinessService = readinessService
        self.workoutRepo = workoutRepo
        self.watchService = watchService
        self.generator = generator ?? WorkoutGenerator(
            calendar: calendar,
            minimumRestSeconds: readinessService.policy.minimumRestSeconds
        )
        self.calculator = calculator ?? ProgressCalculator(calendar: calendar)
        self.calendar = calendar
    }

    func load(on date: Date = .now) async {
        if state.value == nil {
            state = .loading
        }

        do {
            let user = try await userRepo.currentUser()

            async let readinessTask = readinessService.current(for: user.id)
            async let workoutsTask = workoutRepo.workouts(for: user.id)
            let (readiness, workouts) = try await (readinessTask, workoutsTask)

            let todayWorkout = try await resolveTodayWorkout(
                for: user,
                readiness: readiness,
                existing: workouts,
                on: date
            )

            let week = calculator.week(containing: date, joinedAt: user.createdAt, workouts: workouts)
            let streak = calculator.currentStreak(from: workouts, asOf: date)

            state = .loaded(
                Content(
                    user: user,
                    readiness: readiness,
                    todayWorkout: todayWorkout,
                    adaptationInsight: makeAdaptationInsight(for: readiness, workout: todayWorkout),
                    roomSetup: makeRoomSetup(for: todayWorkout),
                    dailyTip: DailyTip.forDate(date, calendar: calendar),
                    week: week,
                    streak: streak
                )
            )
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func observeWatch() async {
        watchStatus = await watchService.status()
        if watchStatus == .notConnected {
            liveHeartRate = nil
        }

        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor [weak self, watchService] in
                for await status in watchService.statusUpdates() {
                    guard let self else { return }
                    self.watchStatus = status
                    if status == .notConnected {
                        self.liveHeartRate = nil
                    }
                }
            }

            group.addTask { @MainActor [weak self, watchService] in
                for await bpm in watchService.heartRateUpdates() {
                    guard let self else { return }
                    self.liveHeartRate = bpm
                }
            }
        }
    }

    func connectWatch() async {
        watchError = nil
        do {
            try await watchService.connect()
        } catch {
            watchError = error.localizedDescription
        }
    }

    private func resolveTodayWorkout(
        for user: User,
        readiness: Readiness,
        existing: [Workout],
        on date: Date
    ) async throws -> Workout? {
        if let alreadyScheduled = existing.first(where: {
            calendar.isDate($0.scheduledDate, inSameDayAs: date)
        }) {
            return alreadyScheduled
        }

        guard let generated = generator.generate(for: user, readiness: readiness, on: date) else {
            return nil
        }

        try await workoutRepo.save(generated)
        return generated
    }

    private func makeAdaptationInsight(for readiness: Readiness, workout: Workout?) -> AdaptationInsight? {
        guard workout != nil else { return nil }

        switch readiness.band {
        case .normal, .crisis:
            return nil
        case .elevated:
            return AdaptationInsight(
                title: "Intensity Capped",
                reason: "Your latest BP is in the elevated range.",
                changes: [
                    "Volume capped to 2 sets per exercise",
                    "Rest extended to 90s between sets"
                ]
            )
        case .high:
            return AdaptationInsight(
                title: "Low-Strain Mode Active",
                reason: "Your latest BP is high (Stage 2), so we lowered strain.",
                changes: [
                    "Switched to seated & wall-supported moves",
                    "Reduced to 2 sets of 8 controlled reps",
                    "Rest extended to 105s between sets"
                ]
            )
        case nil:
            return AdaptationInsight(
                title: "Calibration Mode",
                reason: "No recent BP reading logged yet.",
                changes: [
                    "Lighter 2 × 8 volume until you log BP",
                    "Minimum 90s rest between sets"
                ]
            )
        }
    }

    private func makeRoomSetup(for workout: Workout?) -> [String] {
        guard let workout else { return [] }

        var items: [String] = []
        let ids = Set(workout.exercises.map(\.exerciseID))

        if ids.contains(where: { $0.contains("chair") || $0.contains("seated") }) {
            items.append("Sturdy Chair")
        }
        if ids.contains(where: { $0.contains("wall") }) {
            items.append("Clear Wall")
        }
        if ids.contains(where: { $0.contains("band") }) {
            items.append("Resistance Band")
        }
        if ids.contains(where: { $0.contains("bridge") || $0.contains("bird-dog") }) {
            items.append("Exercise Mat")
        }
        if !items.isEmpty {
            items.append("Grip Shoes")
        }

        return items
    }
}
