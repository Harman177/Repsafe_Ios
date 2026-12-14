//
//  DailyTip.swift
//  RepsafeIOS
//
//  Created by SUPER CHARGE on 14/12/26.
//


import Foundation

struct DailyTip: Equatable, Sendable {
    let title: String
    let body: String

    static func forDate(_ date: Date, calendar: Calendar = .current) -> DailyTip {
        let dayIndex = (calendar.ordinality(of: .day, in: .year, for: date) ?? 1) - 1
        return all[dayIndex % all.count]
    }

    static let all: [DailyTip] = [
        DailyTip(
            title: "Never Hold Your Breath",
            body: "Exhale steadily on every lift. Holding your breath spikes blood pressure fast."
        ),
        DailyTip(
            title: "Rise Slowly Between Moves",
            body: "Pause 5 seconds when moving from floor or chair to standing to prevent dizziness."
        ),
        DailyTip(
            title: "Respect the 60-Second Floor",
            body: "Full rest lets your heart rate settle below 100 bpm before the next set."
        ),
        DailyTip(
            title: "Check BP Before You Train",
            body: "Logging a fresh reading lets RepSafe tailor today's volume to your exact band."
        ),
        DailyTip(
            title: "Hydrate Before & After",
            body: "A glass of water 20 minutes before lifting helps keep blood pressure steady."
        )
    ]
}

