//
//  Models.swift
//  Postpartum Recovery Tracker
//
//  MVP data models for SwiftData
//

import Foundation
import SwiftData

// MARK: - Enums

enum BleedingLevel: String, Codable, CaseIterable {
    case none, light, moderate, heavy

    var displayName: String {
        switch self {
        case .none: return "None"
        case .light: return "Light"
        case .moderate: return "Moderate"
        case .heavy: return "Heavy"
        }
    }
}

enum BleedingColor: String, Codable, CaseIterable {
    case brightRed
    case pink
    case whiteOrYellow

    var friendlyName: String {
        switch self {
        case .brightRed: return "Bright red"
        case .pink: return "Pink/brown"
        case .whiteOrYellow: return "White/yellow"
        }
    }

    var guidance: String {
        switch self {
        case .brightRed:
            return "Bright red bleeding. If heavy or with clots, contact your provider."
        case .pink:
            return "Pink or brown discharge is typical as bleeding tapers."
        case .whiteOrYellow:
            return "White or yellow discharge is common in later recovery."
        }
    }
}

enum Mood: String, Codable, CaseIterable {
    case low
    case okay
    case good

    var friendlyName: String {
        switch self {
        case .low: return "Low"
        case .okay: return "Okay"
        case .good: return "Good"
        }
    }
}

enum SymptomType: String, Codable, CaseIterable {
    case chestPain
    case shortnessOfBreath
    case heavyBleeding
    case severeHeadache
    case legPainSwelling
    case fever
    case other
}

enum AlertLevel: String, Codable, CaseIterable {
    case info
    case attention
    case urgent
}

// MARK: - Models

@Model
final class DailyCheckIn {
    @Attribute(.unique) var id: UUID
    var date: Date
    var painScore: Int
    var bleedingLevelRaw: BleedingLevel
    var bleedingColorRaw: BleedingColor
    var moodRaw: Mood
    var phq2Q1: Bool
    var phq2Q2: Bool
    var temperatureF: Double?
    var notes: String?
    var consentGiven: Bool
    var isLocalOnly: Bool

    init(
        id: UUID = UUID(),
        date: Date,
        painScore: Int,
        bleedingLevel: BleedingLevel,
        bleedingColor: BleedingColor,
        mood: Mood,
        phq2Q1: Bool,
        phq2Q2: Bool,
        temperatureF: Double? = nil,
        notes: String? = nil,
        consentGiven: Bool = false,
        isLocalOnly: Bool = true
    ) {
        self.id = id
        self.date = date
        self.painScore = painScore
        self.bleedingLevelRaw = bleedingLevel
        self.bleedingColorRaw = bleedingColor
        self.moodRaw = mood
        self.phq2Q1 = phq2Q1
        self.phq2Q2 = phq2Q2
        self.temperatureF = temperatureF
        self.notes = notes
        self.consentGiven = consentGiven
        self.isLocalOnly = isLocalOnly
    }

    var bleedingLevel: BleedingLevel { bleedingLevelRaw }
    var bleedingColor: BleedingColor { bleedingColorRaw }
    var mood: Mood { moodRaw }
}

@Model
final class SymptomEvent {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var typeRaw: SymptomType
    var notes: String?
    var isSensitive: Bool

    init(
        id: UUID = UUID(),
        timestamp: Date,
        type: SymptomType,
        notes: String? = nil,
        isSensitive: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.typeRaw = type
        self.notes = notes
        self.isSensitive = isSensitive
    }

    var type: SymptomType { typeRaw }
}

@Model
final class Alert {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var levelRaw: AlertLevel
    var reason: String
    var resolved: Bool
    var isSensitive: Bool

    init(
        id: UUID = UUID(),
        timestamp: Date,
        level: AlertLevel,
        reason: String,
        resolved: Bool = false,
        isSensitive: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.levelRaw = level
        self.reason = reason
        self.resolved = resolved
        self.isSensitive = isSensitive
    }

    var level: AlertLevel { levelRaw }
}
