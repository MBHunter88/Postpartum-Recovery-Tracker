//
//  Postpartum_Recovery_TrackerTests.swift
//  Postpartum Recovery TrackerTests
//
//  Created by Michelle Hunter on 3/12/26.
//

import Foundation
import Testing
import SwiftData
@testable import Postpartum_Recovery_Tracker

struct Postpartum_Recovery_TrackerTests {
    private func makeContainer() throws -> ModelContainer {
        let schema = Schema([
            AppState.self,
            DailyCheckIn.self,
            SymptomEvent.self,
            Alert.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    @Test func evaluateNewCheckInDoesNotCreateDuplicateAlertsForSameDay() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let date = Calendar.current.startOfDay(for: Date())
        let checkIn = DailyCheckIn(
            date: date,
            painScore: 8,
            bleedingLevel: .heavy,
            bleedingColor: .brightRed,
            mood: .low,
            phq2Q1: true,
            phq2Q2: false,
            temperatureF: 101.0
        )

        context.insert(checkIn)
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        let alerts = try context.fetch(FetchDescriptor<Alert>())
        #expect(alerts.count == 3)
    }

    @Test func evaluateNewCheckInCreatesPersistentPainAlertWhenPreviousDayWasHighPain() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        context.insert(
            DailyCheckIn(
                date: yesterday,
                painScore: 8,
                bleedingLevel: .light,
                bleedingColor: .pink,
                mood: .okay,
                phq2Q1: false,
                phq2Q2: false
            )
        )

        let todayCheckIn = DailyCheckIn(
            date: today,
            painScore: 8,
            bleedingLevel: .light,
            bleedingColor: .pink,
            mood: .okay,
            phq2Q1: false,
            phq2Q2: false
        )

        context.insert(todayCheckIn)
        RuleEngine.evaluateNewCheckIn(todayCheckIn, in: context)

        let alerts = try context.fetch(FetchDescriptor<Alert>())
        #expect(alerts.contains(where: { $0.reason == "Persistent severe pain (≥7 for 2 days)" }))
    }

    @Test func providerSummaryMetricsUsePainScoreAndFriendlyMood() {
        let referenceDate = Date()
        let recentCheckIns = [
            DailyCheckIn(
                date: referenceDate,
                painScore: 4,
                bleedingLevel: .light,
                bleedingColor: .pink,
                mood: .good,
                phq2Q1: false,
                phq2Q2: false
            ),
            DailyCheckIn(
                date: referenceDate.addingTimeInterval(-86_400),
                painScore: 6,
                bleedingLevel: .moderate,
                bleedingColor: .brightRed,
                mood: .good,
                phq2Q1: false,
                phq2Q2: false
            )
        ]
        let recentAlerts = [
            Alert(timestamp: referenceDate, level: .attention, reason: "Mood screen positive (PHQ-2)")
        ]

        let metrics = ProviderSummaryMetrics(
            checkIns: recentCheckIns,
            alerts: recentAlerts,
            referenceDate: referenceDate
        )

        #expect(metrics.averagePain == 5)
        #expect(metrics.alertsCount == 1)
        #expect(metrics.moodSummary == "Good")
    }

    @Test func appStateDefaultsToSharedIdentifier() {
        let appState = AppState()

        #expect(appState.id == AppState.sharedID)
    }
}
