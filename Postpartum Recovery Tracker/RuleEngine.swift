//
//  RuleEngine.swift
//  Postpartum Recovery Tracker
//
//  Evaluates new entries and creates Alert records based on MVP rules.
//

import Foundation
import SwiftData

struct EvaluatedAlert: Identifiable, Hashable {
    let id = UUID()
    let triggerKey: String
    let level: AlertLevel
    let reason: String

    var shouldOfferProviderContact: Bool {
        level == .attention || level == .urgent
    }
}

enum RuleEngine {
    private static let calendar = Calendar.current

    // Evaluate a new DailyCheckIn and insert any generated alerts
    @discardableResult
    static func evaluateNewCheckIn(_ checkIn: DailyCheckIn, in context: ModelContext) -> [EvaluatedAlert] {
        var evaluatedAlerts: [EvaluatedAlert] = []

        // Fever >= 100.4°F
        if let temp = checkIn.temperatureF, temp >= 100.4 {
            evaluatedAlerts.append(
                EvaluatedAlert(
                    triggerKey: "checkin.fever",
                    level: .urgent,
                    reason: "Temperature is 100.4°F or higher"
                )
            )
        }

        if let systolic = checkIn.bloodPressureSystolic,
           let diastolic = checkIn.bloodPressureDiastolic {
            if systolic >= 160 || diastolic >= 110 {
                evaluatedAlerts.append(
                    EvaluatedAlert(
                        triggerKey: "checkin.bp.emergency",
                        level: .urgent,
                        reason: "Blood pressure \(systolic)/\(diastolic) is in the emergency range"
                    )
                )
            } else if systolic >= 140 || diastolic >= 90 {
                evaluatedAlerts.append(
                    EvaluatedAlert(
                        triggerKey: "checkin.bp.elevated",
                        level: .attention,
                        reason: "Blood pressure \(systolic)/\(diastolic) is elevated"
                    )
                )
            }
        }

        // Heavy bleeding
        if checkIn.bleedingLevel == .heavy {
            evaluatedAlerts.append(
                EvaluatedAlert(
                    triggerKey: "checkin.bleeding.heavy",
                    level: .urgent,
                    reason: "Heavy bleeding reported"
                )
            )
        }

        // Persistent severe pain (>=7 for today and yesterday)
        if checkIn.painScore >= 7 {
            if let yesterday = startOfDayOffset(from: checkIn.date, days: -1) {
                // Fetch yesterday's check-in (if any) and check pain
                let descriptor = FetchDescriptor<DailyCheckIn>(
                    predicate: #Predicate { $0.date == yesterday }
                )
                if let prior = try? context.fetch(descriptor).first, prior.painScore >= 7 {
                    evaluatedAlerts.append(
                        EvaluatedAlert(
                            triggerKey: "checkin.pain.persistentSevere",
                            level: .attention,
                            reason: "Pain has stayed at 7 or higher for 2 days"
                        )
                    )
                }
            }
        }

        // PHQ-2 positive
        if checkIn.phq2Q1 || checkIn.phq2Q2 {
            evaluatedAlerts.append(
                EvaluatedAlert(
                    triggerKey: "checkin.mood.phq2",
                    level: .attention,
                    reason: "Mood follow-up may be helpful today"
                )
            )
        }

        reconcileAlerts(
            evaluatedAlerts,
            forDayContaining: checkIn.date,
            source: .checkIn,
            in: context
        )
        return evaluatedAlerts
    }

    // Evaluate a new SymptomEvent and insert any generated alerts
    @discardableResult
    static func evaluateNewSymptom(_ event: SymptomEvent, in context: ModelContext) -> [EvaluatedAlert] {
        var evaluatedAlerts: [EvaluatedAlert] = []

        switch event.type {
        case .chestPain:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.chestPain", level: .urgent, reason: "Chest pain"))
        case .shortnessOfBreath:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.shortnessOfBreath", level: .urgent, reason: "Shortness of breath"))
        case .legPainSwelling:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.legPainSwelling", level: .urgent, reason: "One-sided leg pain or swelling"))
        case .heavyBleeding:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.heavyBleeding", level: .urgent, reason: "Heavy bleeding reported"))
        case .fever:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.fever", level: .urgent, reason: "Fever reported"))
        case .severeHeadache:
            evaluatedAlerts.append(EvaluatedAlert(triggerKey: "symptom.severeHeadache", level: .attention, reason: "Severe headache"))
        case .other:
            break
        }

        insertUniqueAlerts(
            evaluatedAlerts,
            forDayContaining: event.timestamp,
            source: .symptomEvent,
            in: context
        )
        return evaluatedAlerts
    }

    // MARK: - Helpers

    private static func reconcileAlerts(
        _ alerts: [EvaluatedAlert],
        forDayContaining date: Date,
        source: AlertSource,
        in context: ModelContext
    ) {
        let existingAlerts = fetchAlerts(forDayContaining: date, source: source, in: context)
        let newKeys = Set(alerts.map(\.triggerKey))

        for existing in existingAlerts where !newKeys.contains(existing.triggerKey) {
            context.delete(existing)
        }

        upsertAlerts(alerts, existingAlerts: existingAlerts, source: source, in: context)
    }

    private static func insertUniqueAlerts(
        _ alerts: [EvaluatedAlert],
        forDayContaining date: Date,
        source: AlertSource,
        in context: ModelContext
    ) {
        let existingAlerts = fetchAlerts(forDayContaining: date, source: source, in: context)
        upsertAlerts(alerts, existingAlerts: existingAlerts, source: source, in: context)
    }

    private static func upsertAlerts(
        _ alerts: [EvaluatedAlert],
        existingAlerts: [Alert],
        source: AlertSource,
        in context: ModelContext
    ) {
        let now = Date()
        let existingByKey = Dictionary(uniqueKeysWithValues: existingAlerts.map { ($0.triggerKey, $0) })

        for alert in alerts {
            if let existing = existingByKey[alert.triggerKey] {
                existing.timestamp = now
                existing.levelRaw = alert.level
                existing.reason = alert.reason
                existing.resolved = false
            } else {
                context.insert(
                    Alert(
                        timestamp: now,
                        level: alert.level,
                        reason: alert.reason,
                        triggerKey: alert.triggerKey,
                        source: source
                    )
                )
            }
        }
    }

    private static func fetchAlerts(
        forDayContaining date: Date,
        source: AlertSource,
        in context: ModelContext
    ) -> [Alert] {
        let dayStart = calendar.startOfDay(for: date)
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return []
        }

        let descriptor = FetchDescriptor<Alert>(
            predicate: #Predicate { alert in
                alert.sourceRaw == source &&
                alert.timestamp >= dayStart &&
                alert.timestamp < dayEnd
            }
        )

        return (try? context.fetch(descriptor)) ?? []
    }

    private static func startOfDayOffset(from date: Date, days: Int) -> Date? {
        guard let d = calendar.date(byAdding: .day, value: days, to: date) else { return nil }
        return calendar.startOfDay(for: d)
    }
}
