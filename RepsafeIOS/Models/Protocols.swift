//
//  Protocols.swift
//  RepsafeIOS
//
//  External boundaries only: persistence (SwiftData later) and hardware (Apple Watch).
//

import Foundation

// MARK: - Persistence Boundaries

protocol UserRepository: Sendable {
    func currentUser() async throws -> User
}

protocol BPReadingRepository: Sendable {
    func readings(for userID: UUID) async throws -> [BPReading]
    func save(_ reading: BPReading) async throws
}

protocol WorkoutRepository: Sendable {
    func workouts(for userID: UUID) async throws -> [Workout]
    /// Inserts a new workout, or updates it when a workout with this id exists.
    func save(_ workout: Workout) async throws
}

protocol MilestoneRepository: Sendable {
    func achieved(for userID: UUID) async throws -> [AchievedMilestone]
    func save(_ record: AchievedMilestone) async throws
}

// MARK: - Apple Watch & Live Biometrics

enum WatchStatus: Equatable, Sendable {
    case notConnected
    case connected
}

protocol WatchService: Sendable {
    func status() async -> WatchStatus
    func statusUpdates() -> AsyncStream<WatchStatus>
    /// Beats per minute, arriving while the watch is monitoring.
    func heartRateUpdates() -> AsyncStream<Int>
    func connect() async throws
}

