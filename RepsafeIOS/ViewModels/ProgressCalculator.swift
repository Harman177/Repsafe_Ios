//
//  ProgressCalculator.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 14/12/26.
//



import Foundation

struct WeekDay: Identifiable, Equatable, Sendable {
    enum State: Equatable, Sendable {
        case beforeJoin
        case completed
        case endedEarly
        case missed
        case upcoming
    }

    let date: Date
    let state: State
    let isToday: Bool

    var id: Date { date }
}

struct ProgressCalculator: Sendable {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func week(containing date: Date, joinedAt: Date, workouts: [Workout]) -> [WeekDay] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else {
            return []
        }

        let today = calendar.startOfDay(for: date)
        let joinDay = calendar.startOfDay(for: joinedAt)
        let statusByDay = bestStatusByDay(from: workouts)

        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: weekInterval.start) else {
                return nil
            }
            let dayStart = calendar.startOfDay(for: day)
            let state = resolveState(for: dayStart, today: today, joinDay: joinDay, workoutStatus: statusByDay[dayStart])
            return WeekDay(date: dayStart, state: state, isToday: dayStart == today)
        }
    }

    /// Protects streak for both `.completed` and safely `.endedEarly` sessions.
    func currentStreak(from workouts: [Workout], asOf date: Date) -> Int {
        let activeDays = Set(
            workouts
                .filter(\.isPartOfHistory)
                .map { calendar.startOfDay(for: $0.finishedAt ?? $0.scheduledDate) }
        )

        let today = calendar.startOfDay(for: date)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
            return 0
        }

        var cursor = activeDays.contains(today) ? today : yesterday
        var streak = 0

        while activeDays.contains(cursor) {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: cursor) else {
                break
            }
            cursor = previousDay
        }

        return streak
    }

    private func bestStatusByDay(from workouts: [Workout]) -> [Date: Status] {
        var result: [Date: Status] = [:]
        for workout in workouts where workout.isPartOfHistory {
            let day = calendar.startOfDay(for: workout.finishedAt ?? workout.scheduledDate)
            if result[day] != .completed {
                result[day] = workout.status
            }
        }
        return result
    }

    private func resolveState(for day: Date, today: Date, joinDay: Date, workoutStatus: Status?) -> WeekDay.State {
        if day < joinDay { return .beforeJoin }
        if workoutStatus == .completed { return .completed }
        if workoutStatus == .endedEarly { return .endedEarly }
        if day < today { return .missed }
        return .upcoming
    }
}
