//
//  RuleEngine.swift
//  Postpartum Recovery Tracker
//
//  Evaluates new entries and creates Alert records based on MVP rules.
//

import Foundation
import SwiftData

enum RuleEngine {
    private static let calendar = Calendar.current

    // Evaluate a new DailyCheckIn and insert any generated alerts
    static func evaluateNewCheckIn(_ checkIn: DailyCheckIn, in context: ModelContext) {
        var alerts: [Alert] = []
        let now = Date()

        // Fever >= 100.4°F
        if let temp = checkIn.temperatureF, temp >= 100.4 {
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Fever ≥ 100.4°F"))
        }

        // Heavy bleeding
        if checkIn.bleedingLevel == .heavy {
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Heavy bleeding"))
        }

        // Persistent severe pain (>=7 for today and yesterday)
        if checkIn.painScore >= 7 {
            if let yesterday = startOfDayOffset(from: checkIn.date, days: -1) {
                // Fetch yesterday's check-in (if any) and check pain
                let descriptor = FetchDescriptor<DailyCheckIn>(
                    predicate: #Predicate { $0.date == yesterday }
                )
                if let prior = try? context.fetch(descriptor).first, prior.painScore >= 7 {
                    alerts.append(Alert(timestamp: now, level: .attention, reason: "Persistent severe pain (≥7 for 2 days)"))
                }
            }
        }

        // PHQ-2 positive
        if checkIn.phq2Q1 || checkIn.phq2Q2 {
            alerts.append(Alert(timestamp: now, level: .attention, reason: "Mood screen positive (PHQ-2)"))
        }

        // Insert all generated alerts
        insertUniqueAlerts(alerts, forDayContaining: checkIn.date, in: context)
    }

    // Evaluate a new SymptomEvent and insert any generated alerts
    static func evaluateNewSymptom(_ event: SymptomEvent, in context: ModelContext) {
        var alerts: [Alert] = []
        let now = Date()

        switch event.type {
        case .chestPain:
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Chest pain"))
        case .shortnessOfBreath:
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Shortness of breath"))
        case .legPainSwelling:
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Leg pain/swelling"))
        case .heavyBleeding:
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Heavy bleeding"))
        case .fever:
            alerts.append(Alert(timestamp: now, level: .urgent, reason: "Fever"))
        case .severeHeadache:
            alerts.append(Alert(timestamp: now, level: .attention, reason: "Severe headache"))
        case .other:
            break
        }

        insertUniqueAlerts(alerts, forDayContaining: event.timestamp, in: context)
    }

    // MARK: - Helpers

    private static func insertUniqueAlerts(_ alerts: [Alert], forDayContaining date: Date, in context: ModelContext) {
        for alert in alerts where !hasAlert(with: alert.reason, onSameDayAs: date, in: context) {
            context.insert(alert)
        }
    }

    private static func hasAlert(with reason: String, onSameDayAs date: Date, in context: ModelContext) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return false
        }

        let descriptor = FetchDescriptor<Alert>(
            predicate: #Predicate { alert in
                alert.reason == reason &&
                alert.timestamp >= dayStart &&
                alert.timestamp < dayEnd
            }
        )

        return (try? context.fetchCount(descriptor)) ?? 0 > 0
    }

    private static func startOfDayOffset(from date: Date, days: Int) -> Date? {
        guard let d = calendar.date(byAdding: .day, value: days, to: date) else { return nil }
        return calendar.startOfDay(for: d)
    }
}
