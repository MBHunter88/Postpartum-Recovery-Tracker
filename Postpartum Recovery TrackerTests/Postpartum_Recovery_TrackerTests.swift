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
        PersistenceController.inMemory()
    }

    private func makeLegacyStoreURL(testName: String = #function) -> URL {
        let sanitizedName = testName.replacingOccurrences(of: #"[^A-Za-z0-9_-]"#, with: "-", options: .regularExpression)
        return FileManager.default.temporaryDirectory
            .appendingPathComponent("PostpartumRecoveryTrackerTests", isDirectory: true)
            .appendingPathComponent("\(sanitizedName)-\(UUID().uuidString).store")
    }

    private func seedLegacyV1Store(at url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true,
            attributes: nil
        )

        let schema = Schema(versionedSchema: RecoverySchemaV1.self)
        let configuration = ModelConfiguration(schema: schema, url: url)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)

        context.insert(
            RecoverySchemaV1.DailyCheckIn(
                date: Date(timeIntervalSince1970: 1_710_000_000),
                painScore: 7,
                bleedingLevel: .heavy,
                lochiaColor: .rubra,
                moodScore: 2,
                phq2Q1: true,
                phq2Q2: false,
                temperatureF: 100.9,
                notes: "Legacy seeded check-in"
            )
        )
        context.insert(
            RecoverySchemaV1.SymptomEvent(
                timestamp: Date(timeIntervalSince1970: 1_710_000_600),
                type: .fever,
                notes: "Legacy symptom"
            )
        )
        context.insert(
            RecoverySchemaV1.Alert(
                timestamp: Date(timeIntervalSince1970: 1_710_001_200),
                level: .attention,
                reason: "Legacy alert reason"
            )
        )

        try context.save()
    }

    private func seedLegacyV2Store(at url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true,
            attributes: nil
        )

        let schema = Schema(versionedSchema: RecoverySchemaV2.self)
        let configuration = ModelConfiguration(schema: schema, url: url)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)

        context.insert(
            RecoverySchemaV2.UserProfile(
                name: "Jordan",
                deliveryDate: Date(timeIntervalSince1970: 1_710_100_000),
                careTeamPrimaryName: "Dr. Rivera",
                careTeamPrimaryRole: "OB-GYN",
                careTeamPrimaryPhone: "(555) 111-2222",
                careTeamPrimaryEmail: "dr.rivera@example.com",
                careTeamSecondaryName: "Sam Lee",
                careTeamSecondaryRole: "Lactation consultant",
                careTeamSecondaryPhone: "(555) 333-4444",
                careTeamSecondaryEmail: "sam.lee@example.com",
                medicalProviderName: "Dr. Rivera",
                medicalProviderPhone: "(555) 111-2222",
                doulaName: "Avery",
                doulaPhone: "(555) 777-8888",
                emergencyContactName: "Morgan",
                emergencyContactPhone: "(555) 999-0000"
            )
        )

        try context.save()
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
        #expect(Set(alerts.map(\.triggerKey)).count == 3)
    }

    @Test func contactActionRouterSanitizesFormattedPhoneNumbers() {
        #expect(ContactActionRouter.sanitizedPhoneNumber(from: "+1 (555) 123-4567") == "15551234567")
        #expect(ContactActionRouter.sanitizedPhoneNumber(from: "  ") == nil)
    }

    @Test func contactActionRouterBuildsSmsUrlsWithRecipientFallbacks() {
        let urls = ContactActionRouter.smsURLs(phoneNumber: "15551234567")

        #expect(urls.contains(URL(string: "sms://open?addresses=15551234567")!))
        #expect(urls.contains(URL(string: "sms:15551234567")!))
        #expect(urls.contains(URL(string: "sms://15551234567")!))
    }

    @Test func contactActionRouterEncodesSmsBody() {
        let urls = ContactActionRouter.smsURLs(phoneNumber: "15551234567", body: "Checking in soon?")

        #expect(urls.contains(URL(string: "sms://open?addresses=15551234567&body=Checking%20in%20soon?")!))
        #expect(urls.contains(URL(string: "sms:15551234567&body=Checking%20in%20soon?")!))
    }

    @Test func evaluateNewCheckInReturnsHighPriorityAlertsForImmediatePresentation() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let checkIn = DailyCheckIn(
            date: Calendar.current.startOfDay(for: Date()),
            painScore: 4,
            bleedingLevel: .heavy,
            bleedingColor: .brightRed,
            mood: .okay,
            phq2Q1: false,
            phq2Q2: false,
            temperatureF: 100.8
        )

        context.insert(checkIn)
        let evaluatedAlerts = RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        #expect(evaluatedAlerts.count == 2)
        #expect(evaluatedAlerts.allSatisfy(\.shouldOfferProviderContact))
    }

    @Test func evaluateNewCheckInCreatesAttentionAlertForElevatedBloodPressure() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let checkIn = DailyCheckIn(
            date: Calendar.current.startOfDay(for: Date()),
            painScore: 2,
            bleedingLevel: .light,
            bleedingColor: .pink,
            mood: .good,
            phq2Q1: false,
            phq2Q2: false,
            bloodPressureSystolic: 144,
            bloodPressureDiastolic: 92
        )

        context.insert(checkIn)
        let evaluatedAlerts = RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        #expect(evaluatedAlerts.contains {
            $0.level == .attention &&
            $0.reason.contains("144/92") &&
            $0.triggerKey == "checkin.bp.elevated"
        })
    }

    @Test func evaluateNewCheckInCreatesUrgentAlertForEmergencyBloodPressure() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let checkIn = DailyCheckIn(
            date: Calendar.current.startOfDay(for: Date()),
            painScore: 2,
            bleedingLevel: .light,
            bleedingColor: .pink,
            mood: .good,
            phq2Q1: false,
            phq2Q2: false,
            bloodPressureSystolic: 162,
            bloodPressureDiastolic: 111
        )

        context.insert(checkIn)
        let evaluatedAlerts = RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        #expect(evaluatedAlerts.contains {
            $0.level == .urgent &&
            $0.reason.contains("162/111") &&
            $0.triggerKey == "checkin.bp.emergency"
        })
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
        #expect(alerts.contains(where: { $0.reason == "Pain has stayed at 7 or higher for 2 days" }))
    }

    @Test func evaluateUpdatedCheckInRemovesStaleAlertsAndKeepsCurrentOnesOnly() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let today = Calendar.current.startOfDay(for: Date())

        let checkIn = DailyCheckIn(
            date: today,
            painScore: 4,
            bleedingLevel: .heavy,
            bleedingColor: .brightRed,
            mood: .low,
            phq2Q1: true,
            phq2Q2: false,
            temperatureF: 101.2
        )

        context.insert(checkIn)
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        checkIn.bleedingLevelRaw = .light
        checkIn.phq2Q1 = false
        checkIn.temperatureF = nil
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        let alerts = try context.fetch(FetchDescriptor<Alert>())
        #expect(alerts.isEmpty)
    }

    @Test func evaluateUpdatedBloodPressureCheckInUpdatesExistingAlertInsteadOfDuplicating() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let today = Calendar.current.startOfDay(for: Date())

        let checkIn = DailyCheckIn(
            date: today,
            painScore: 2,
            bleedingLevel: .light,
            bleedingColor: .pink,
            mood: .good,
            phq2Q1: false,
            phq2Q2: false,
            bloodPressureSystolic: 144,
            bloodPressureDiastolic: 92
        )

        context.insert(checkIn)
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        checkIn.bloodPressureSystolic = 150
        checkIn.bloodPressureDiastolic = 100
        RuleEngine.evaluateNewCheckIn(checkIn, in: context)

        let alerts = try context.fetch(FetchDescriptor<Alert>())
        #expect(alerts.count == 1)
        #expect(alerts.first?.triggerKey == "checkin.bp.elevated")
        #expect(alerts.first?.reason.contains("150/100") == true)
    }

    @Test func evaluateNewSymptomCreatesUrgentAlertWithSourceMetadata() throws {
        let container = try makeContainer()
        let context = ModelContext(container)

        let event = SymptomEvent(
            timestamp: Date(),
            type: .chestPain,
            notes: "Started suddenly",
            isSensitive: true
        )

        context.insert(event)
        let evaluatedAlerts = RuleEngine.evaluateNewSymptom(event, in: context)
        let alerts = try context.fetch(FetchDescriptor<Alert>())

        #expect(evaluatedAlerts.count == 1)
        #expect(evaluatedAlerts.first?.triggerKey == "symptom.chestPain")
        #expect(alerts.first?.source == .symptomEvent)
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
        #expect(metrics.moodSummary == "Doing okay")
    }

    @Test func appStateDefaultsToSharedIdentifier() {
        let appState = AppState()

        #expect(appState.id == AppState.sharedID)
        #expect(appState.remindersEnabled == false)
        #expect(appState.reminderHour == 9)
        #expect(appState.reminderMinute == 0)
    }

    @Test func migrationPlanMigratesLegacyV1StoreIntoCurrentSchema() throws {
        let storeURL = makeLegacyStoreURL()
        try seedLegacyV1Store(at: storeURL)

        let container = PersistenceController.makeContainer(url: storeURL)
        let context = ModelContext(container)

        let migratedCheckIns = try context.fetch(FetchDescriptor<DailyCheckIn>())
        let migratedCheckIn = try #require(migratedCheckIns.first)
        #expect(migratedCheckIn.bleedingColor == .brightRed)
        #expect(migratedCheckIn.mood == .low)
        #expect(migratedCheckIn.consentGiven == false)
        #expect(migratedCheckIn.isLocalOnly == true)

        let migratedSymptoms = try context.fetch(FetchDescriptor<SymptomEvent>())
        #expect(migratedSymptoms.first?.isSensitive == false)

        let migratedAlerts = try context.fetch(FetchDescriptor<Alert>())
        let migratedAlert = try #require(migratedAlerts.first)
        #expect(migratedAlert.triggerKey == "Legacy alert reason")
        #expect(migratedAlert.source == .unknown)
        #expect(migratedAlert.isSensitive == false)

        let appStates = try context.fetch(FetchDescriptor<AppState>())
        let userProfiles = try context.fetch(FetchDescriptor<UserProfile>())
        #expect(appStates.count == 1)
        #expect(userProfiles.count == 1)
    }

    @Test func migrationPlanConvertsLegacyCareTeamFieldsIntoListBasedContacts() throws {
        let storeURL = makeLegacyStoreURL()
        try seedLegacyV2Store(at: storeURL)

        let container = PersistenceController.makeContainer(url: storeURL)
        let context = ModelContext(container)

        let profiles = try context.fetch(FetchDescriptor<UserProfile>())
        let profile = try #require(profiles.first)

        #expect(profile.careTeam.count == 2)
        #expect(profile.careTeam[0].name == "Dr. Rivera")
        #expect(profile.careTeam[0].role == "OB-GYN")
        #expect(profile.careTeam[0].email == "dr.rivera@example.com")
        #expect(profile.careTeam[1].name == "Sam Lee")
        #expect(profile.careTeam[1].role == "Lactation consultant")
        #expect(profile.preferredCareTeamContact.name == "Dr. Rivera")
        #expect(profile.effectiveEmergencyContactName == "Morgan")
    }
}
