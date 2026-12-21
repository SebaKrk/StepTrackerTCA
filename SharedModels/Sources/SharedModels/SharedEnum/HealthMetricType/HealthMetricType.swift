//
//  HealthMetricType.swift
//  SharedModels
//
//  Created by Sebastian Sciuba on 18/10/2025.
//

import Foundation

public enum HealthMetricType: String, CaseIterable, Identifiable, Sendable {
    
    case rhr
    case hrv
    case sleep
    case activity
    
    public var id: String { rawValue }
    
    public var icon: String {
        switch self {
        case .rhr: return "heart.fill"
        case .hrv: return "waveform.path.ecg"
        case .sleep: return "bed.double.fill"
        case .activity: return "flame.fill"
        }
    }

    /// Lowest number of points this component can contribute to readiness.
    ///
    /// Lives here rather than in each calculator so the scoring range, the
    /// widget and the stored history cannot drift apart.
    public var minScore: Int {
        switch self {
        case .rhr: return -15
        case .hrv: return -15
        case .sleep: return -15
        case .activity: return -5
        }
    }

    /// Highest number of points this component can contribute to readiness.
    public var maxScore: Int {
        switch self {
        case .rhr: return 15
        case .hrv: return 15
        case .sleep: return 15
        case .activity: return 5
        }
    }

    public var title: String {
        switch self {
        case .rhr:
            return String(localized: "RHR", bundle: .module)
        case .hrv:
            return String(localized: "HRV", bundle: .module)
        case .sleep:
            return String(localized: "Sleep", bundle: .module)
        case .activity:
            return String(localized: "Activity", bundle: .module)
        }
    }
    
    public var fullName: String {
        switch self {
        case .rhr:
            return String(localized: "Resting Heart Rate", bundle: .module)
        case .hrv:
            return String(localized: "Heart Rate Variability", bundle: .module)
        case .sleep:
            return String(localized: "Sleep Quality", bundle: .module)
        case .activity:
            return String(localized: "Activity Level", bundle: .module)
        }
    }
    
    public var description: String {
        switch self {
        case .rhr:
            return String(localized: "Resting heart rate (RHR) is the number of heartbeats per minute at rest. Lower values usually indicate better cardiovascular fitness and recovery. The value shown is the resting heart rate of the previous day, a daily figure your Apple Watch calculates, compared with your own norm. Each point on the chart is that figure for one day; a day without a reading has no point. Only readings recorded by Apple Health (your watch) are used.", bundle: .module)
            
        case .hrv:
            return String(localized: "Heart rate variability (HRV) measures the time variation between consecutive heartbeats. Higher HRV suggests better nervous-system balance and training readiness. It is one of the best recovery indicators. The value shown is the average of the readings recorded during last night, compared with your own norm. Each point on the chart is the same average for one night, placed on the day you woke up. Only readings recorded by Apple Health (your watch) are used.", bundle: .module)
            
        case .sleep:
            return String(localized: "Sleep is shown as the time you were actually asleep last night, compared with your own norm. Each point on the chart is one night, placed on the day you woke up. Only sleep recorded by Apple Health (your watch) is used. More sleep than usual helps recovery and training readiness. 7–9 hours are recommended for adults.", bundle: .module)
            
        case .activity:
            return String(localized: "The value shown is the active energy you burned on the previous day, compared with your own average. Each point on the chart is one full day. A much heavier day than usual can lower today's readiness. Monitoring training load helps avoid overtraining.", bundle: .module)
        }
    }
    
    public var unit: String {
        switch self {
        case .rhr: return "bpm"
        case .hrv: return "ms"
        case .sleep: return String(localized: "hours", bundle: .module)
        case .activity: return "kcal"
        }
    }
    
    /// Why this metric has nothing to show.
    ///
    /// States the absence and stops there. The earlier wording told the user to
    /// check the Health app or start tracking sleep — instructions that read as a
    /// fault report, and sent people looking for a problem on a morning when the
    /// Watch simply had not synced yet.
    /// Whether the metric is read from the night itself.
    ///
    /// Only these two wait for the night to close. The other two are whole days
    /// that already ended, so telling the user they wait on sleep is untrue.
    public var isMeasuredDuringSleep: Bool {
        switch self {
        case .hrv, .sleep: return true
        case .rhr, .activity: return false
        }
    }

    public var missingDataMessage: String {
        switch self {
        case .rhr:
            return String(localized: "No resting heart rate for this day yet.", defaultValue: "No resting heart rate for this day yet.", bundle: .module)
        case .hrv:
            return String(localized: "No HRV recorded for this night yet.", defaultValue: "No HRV recorded for this night yet.", bundle: .module)
        case .sleep:
            return String(localized: "No sleep recorded for this night yet.", defaultValue: "No sleep recorded for this night yet.", bundle: .module)
        case .activity:
            return String(localized: "No activity recorded for yesterday yet.", defaultValue: "No activity recorded for yesterday yet.", bundle: .module)
        }
    }
    
}
