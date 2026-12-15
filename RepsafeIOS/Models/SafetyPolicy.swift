//
//  SafetyPolicy.swift
//
//  The single place that decides "how hard may this person train right now?".
//  Home, Discover and the live session all ask it, so screens can never disagree.
//
//  Every number below comes from the RepSafe evidence document:
//    - BP bands: "systolic / diastolic effect" tables (AHA, ACSM), reviewed by the doctor in meet 2.
//    - Heart rate: doctor's feedback, meet 2 (stop at 85% of 220 - age, rest until HR is below 100,
//      at least 1 minute of rest for BP patients).
//    - Extra rest of 30 s: "safety check during workout", caution zone.
//
import Foundation

/// How high ONE blood pressure number is. The same four bands exist for the top and
/// the bottom number, and they follow the order of the evidence tables.
enum BPBand: Comparable {
    case normal     // full planned intensity
    case elevated   // stage 1: capped intensity, longer rest
    case high       // stage 2: low-strain mode (no heavy loads, short isometric holds)
    case crisis     // workout blocked, show the rest and medical advice screen
}

/// What the app knows about today's blood pressure.
enum Readiness: Equatable {
    /// A recent reading exists. `band` is the worse of its two numbers.
    case reading(BPReading, band: BPBand)
    /// No recent reading. The engine starts a low-intensity calibration workout and
    /// never unlocks full volume (evidence doc: "if the user does not log his BP readings").
    case baseline(last: BPReading?)

    var latestReading: BPReading? {
        switch self {
        case .reading(let reading, _): return reading
        case .baseline(let last): return last
        }
    }

    var band: BPBand? {
        if case .reading(_, let band) = self { return band }
        return nil
    }
    
    var needsFreshReading: Bool {
            if case .baseline = self { return true }
            return false
        }

        /// True if there is an older reading in history that is now past the 24h window.
    var hasStaleReading: Bool {
            if case .baseline(let last) = self { return last != nil }
            return false
        }

    /// Only a crisis reading blocks training.
    var allowsTraining: Bool { band != .crisis }
}

struct SafetyPolicy {
    static let defaultMaxReadingAge: TimeInterval = 24 * 60 * 60

    // MARK: Blood pressure (mmHg). Each value is where that band STARTS.

    var elevatedSystolic = 130
    var highSystolic = 140
    var crisisSystolic = 180

    var elevatedDiastolic = 80
    var highDiastolic = 90
    var crisisDiastolic = 120

    // MARK: Heart rate and rest

    /// Stop the workout at this fraction of the maximum heart rate (220 - age).
    var stopFractionOfMaxHeartRate = 0.85
    /// After rest, heart rate must be BELOW this, otherwise rest is extended.
    var restRecoveryHeartRate = 100
    /// Doctor: give every BP patient at least one minute of rest.
    var minimumRestSeconds = 60
    /// Added to the rest timer when the heart rate has not recovered.
    var extraRestSeconds = 30

  

    /// How long a BP reading stays usable. For test we are passing a number otherwise not needed.
    let maxReadingAge: TimeInterval

    init(maxReadingAge: TimeInterval = SafetyPolicy.defaultMaxReadingAge) {
        self.maxReadingAge = maxReadingAge
    }

    // MARK: Blood pressure

    func systolicBand(_ value: Int) -> BPBand {
        if value >= crisisSystolic { return .crisis }
        if value >= highSystolic { return .high }
        if value >= elevatedSystolic { return .elevated }
        return .normal
    }

    func diastolicBand(_ value: Int) -> BPBand {
        if value >= crisisDiastolic { return .crisis }
        if value >= highDiastolic { return .high }
        if value >= elevatedDiastolic { return .elevated }
        return .normal
    }

    /// The worse of the two numbers decides.
    func band(for reading: BPReading) -> BPBand {
        max(systolicBand(reading.systolic), diastolicBand(reading.diastolic))
    }

    func readiness(latest: BPReading?, now: Date) -> Readiness {
        guard let latest else { return .baseline(last: nil) }
        guard now.timeIntervalSince(latest.measuredAt) <= maxReadingAge else {
            return .baseline(last: latest)
        }
        return .reading(latest, band: band(for: latest))
    }

    // MARK: Heart rate

    func maxHeartRate(age: Int) -> Int { 220 - age }

    /// The heart rate at which the workout must stop. nil when the age is unknown.
    func stopHeartRate(age: Int?) -> Int? {
        guard let age else { return nil }
        return Int((Double(maxHeartRate(age: age)) * stopFractionOfMaxHeartRate).rounded())
    }

    func shouldStop(heartRate: Int, age: Int?) -> Bool {
        guard let limit = stopHeartRate(age: age) else { return false }
        return heartRate >= limit
    }

    func needsMoreRest(heartRate: Int) -> Bool {
        heartRate >= restRecoveryHeartRate
    }
}

/// Fetches the readings and applies the policy.
struct ReadinessService {
    let readings: any BPReadingRepository
    let policy: SafetyPolicy
    var now: @Sendable () -> Date = { Date() }

    func current(for userID: UUID) async throws -> Readiness {
        let all = try await readings.readings(for: userID)
        let latest = all.max { $0.measuredAt < $1.measuredAt }
        return policy.readiness(latest: latest, now: now())
    }
}

