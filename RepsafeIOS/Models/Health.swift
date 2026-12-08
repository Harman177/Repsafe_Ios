//
//  BloodPressureReading.swift
//  MyApp
//
//  Created by SUPER CHARGE on 08/12/26.
//

import Foundation

/// A validated blood pressure measurement. An invalid value cannot be constructed,
/// whether it comes from the keyboard or from decoded JSON.
struct BloodPressureReading: Identifiable, Codable, Hashable, Sendable {
    /// Typo guards for data entry. These are NOT clinical safety limits.
    static let plausibleSystolic = 60...260
    static let plausibleDiastolic = 30...200

    let id: UUID
    let accountID: UUID        // Whose reading this is
    let systolic: Int          // mmHg
    let diastolic: Int         // mmHg
    let measuredAt: Date
    let context: Context
    let source: Source

    enum Context: String, Codable, CaseIterable, Sendable {
        case beforeWorkout, atRest
    }

    enum Source: String, Codable, Sendable {
        case manualEntry, healthKit
    }

    enum ValidationError: Error, Equatable {
        case systolicOutOfRange, diastolicOutOfRange, systolicNotAboveDiastolic
    }

    init(id: UUID = UUID(), accountID: UUID, systolic: Int, diastolic: Int, measuredAt: Date,
         context: Context, source: Source) throws {
        guard Self.plausibleSystolic.contains(systolic) else { throw ValidationError.systolicOutOfRange }
        guard Self.plausibleDiastolic.contains(diastolic) else { throw ValidationError.diastolicOutOfRange }
        guard systolic > diastolic else { throw ValidationError.systolicNotAboveDiastolic }
        self.id = id
        self.accountID = accountID
        self.systolic = systolic
        self.diastolic = diastolic
        self.measuredAt = measuredAt
        self.context = context
        self.source = source
    }

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(id: c.decode(UUID.self, forKey: .id),
                      accountID: c.decode(UUID.self, forKey: .accountID),
                      systolic: c.decode(Int.self, forKey: .systolic),
                      diastolic: c.decode(Int.self, forKey: .diastolic),
                      measuredAt: c.decode(Date.self, forKey: .measuredAt),
                      context: c.decode(Context.self, forKey: .context),
                      source: c.decode(Source.self, forKey: .source))
    }
}

struct HeartRateSample: Codable, Hashable, Sendable {
    let beatsPerMinute: Int
    let recordedAt: Date
}

struct SleepSummary: Codable, Equatable, Sendable {
    let asleepDuration: TimeInterval
    let endedAt: Date
}

enum WatchStatus: Equatable, Sendable {
    case notPaired
    case pairedNotReachable
    case connected
}

/// Limits come from clinically reviewed configuration. No defaults on purpose.
struct SafetyThresholds: Codable, Equatable, Sendable {
    let pauseAtSystolic: Int
    let pauseAtDiastolic: Int
    let recoveryHeartRate: Int
    let maximumReadingAge: TimeInterval
}

/// The verdict on whether strength training is allowed right now.
/// A missing or stale reading is its own case, never silently "safe".
enum Readiness: Equatable, Sendable {
    case cleared(BloodPressureReading)
    case paused(BloodPressureReading)
    case needsReading
}
