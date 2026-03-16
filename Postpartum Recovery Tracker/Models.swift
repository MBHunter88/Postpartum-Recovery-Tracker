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

enum LochiaColor: String, Codable, CaseIterable {
    case rubra
    case serosa
    case alba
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

extension BleedingColor {
    init(legacyLochiaColor: LochiaColor) {
        switch legacyLochiaColor {
        case .rubra:
            self = .brightRed
        case .serosa:
            self = .pink
        case .alba:
            self = .whiteOrYellow
        }
    }

    var legacyLochiaColor: LochiaColor {
        switch self {
        case .brightRed:
            return .rubra
        case .pink:
            return .serosa
        case .whiteOrYellow:
            return .alba
        }
    }
}

enum Mood: String, Codable, CaseIterable {
    case good
    case okay
    case overwhelmed
    case low

    var friendlyName: String {
        switch self {
        case .good: return "Doing okay"
        case .okay: return "Tired and emotional"
        case .overwhelmed: return "Overwhelmed"
        case .low: return "Having a hard day"
        }
    }

    var supportText: String {
        switch self {
        case .good:
            return "Steady enough for today."
        case .okay:
            return "A little tender, teary, or worn down."
        case .overwhelmed:
            return "A lot feels heavy right now."
        case .low:
            return "Today feels especially hard."
        }
    }
}

extension Mood {
    init(legacyMoodScore: Int) {
        switch legacyMoodScore {
        case ...2:
            self = .low
        case 3:
            self = .overwhelmed
        case 4:
            self = .okay
        default:
            self = .good
        }
    }

    var legacyMoodScore: Int {
        switch self {
        case .low:
            return 1
        case .overwhelmed:
            return 3
        case .okay:
            return 4
        case .good:
            return 5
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

enum AlertSource: String, Codable {
    case checkIn
    case symptomEvent
    case unknown
}

// MARK: - Models

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var birthDate: Date?
    var deliveryDate: Date?
    var careTeam: [CareTeamContact]
    var careTeamPrimaryName: String
    var careTeamPrimaryRole: String
    var careTeamPrimaryPhone: String
    var careTeamPrimaryEmail: String
    var careTeamSecondaryName: String
    var careTeamSecondaryRole: String
    var careTeamSecondaryPhone: String
    var careTeamSecondaryEmail: String
    var medicalProviderName: String
    var medicalProviderPhone: String
    var doulaName: String
    var doulaPhone: String
    var emergencyContactName: String
    var emergencyContactPhone: String
    var partnerContactName: String
    var partnerContactPhone: String
    var usePartnerAsEmergencyContact: Bool
    var welcomePhotoData: Data?

    init(
        id: UUID = UUID(),
        name: String = "",
        birthDate: Date? = nil,
        deliveryDate: Date? = nil,
        careTeam: [CareTeamContact] = [],
        careTeamPrimaryName: String = "",
        careTeamPrimaryRole: String = "",
        careTeamPrimaryPhone: String = "",
        careTeamPrimaryEmail: String = "",
        careTeamSecondaryName: String = "",
        careTeamSecondaryRole: String = "",
        careTeamSecondaryPhone: String = "",
        careTeamSecondaryEmail: String = "",
        medicalProviderName: String = "",
        medicalProviderPhone: String = "",
        doulaName: String = "",
        doulaPhone: String = "",
        emergencyContactName: String = "",
        emergencyContactPhone: String = "",
        partnerContactName: String = "",
        partnerContactPhone: String = "",
        usePartnerAsEmergencyContact: Bool = false,
        welcomePhotoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
        self.deliveryDate = deliveryDate
        self.careTeam = careTeam
        self.careTeamPrimaryName = careTeamPrimaryName
        self.careTeamPrimaryRole = careTeamPrimaryRole
        self.careTeamPrimaryPhone = careTeamPrimaryPhone
        self.careTeamPrimaryEmail = careTeamPrimaryEmail
        self.careTeamSecondaryName = careTeamSecondaryName
        self.careTeamSecondaryRole = careTeamSecondaryRole
        self.careTeamSecondaryPhone = careTeamSecondaryPhone
        self.careTeamSecondaryEmail = careTeamSecondaryEmail
        self.medicalProviderName = medicalProviderName
        self.medicalProviderPhone = medicalProviderPhone
        self.doulaName = doulaName
        self.doulaPhone = doulaPhone
        self.emergencyContactName = emergencyContactName
        self.emergencyContactPhone = emergencyContactPhone
        self.partnerContactName = partnerContactName
        self.partnerContactPhone = partnerContactPhone
        self.usePartnerAsEmergencyContact = usePartnerAsEmergencyContact
        self.welcomePhotoData = welcomePhotoData
    }

    var hasProviderContact: Bool {
        !preferredCareTeamContact.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !preferredCareTeamContact.phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !preferredCareTeamContact.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var careTeamContacts: [CareTeamContact] {
        let currentContacts = careTeam.filter(\.hasAnyValue)
        if !currentContacts.isEmpty {
            return currentContacts
        }

        let preferredPrimary = CareTeamContact(
            name: careTeamPrimaryName,
            role: careTeamPrimaryRole,
            phone: careTeamPrimaryPhone,
            email: careTeamPrimaryEmail
        )
        let preferredSecondary = CareTeamContact(
            name: careTeamSecondaryName,
            role: careTeamSecondaryRole,
            phone: careTeamSecondaryPhone,
            email: careTeamSecondaryEmail
        )

        var contacts = [preferredPrimary, preferredSecondary].filter(\.hasAnyValue)

        if contacts.isEmpty {
            let fallbackPrimary = CareTeamContact(
                name: medicalProviderName,
                role: "Medical provider",
                phone: medicalProviderPhone,
                email: ""
            )
            let fallbackSecondary = CareTeamContact(
                name: doulaName,
                role: "Doula",
                phone: doulaPhone,
                email: ""
            )
            contacts = [fallbackPrimary, fallbackSecondary].filter(\.hasAnyValue)
        }

        return contacts
    }

    var preferredCareTeamContact: CareTeamContact {
        careTeamContacts.first ?? .empty
    }

    var effectiveEmergencyContactName: String {
        if usePartnerAsEmergencyContact {
            return partnerContactName
        }
        return emergencyContactName
    }

    var effectiveEmergencyContactPhone: String {
        if usePartnerAsEmergencyContact {
            return partnerContactPhone
        }
        return emergencyContactPhone
    }
}

struct CareTeamContact: Identifiable, Hashable, Codable {
    var id: UUID
    var name: String
    var role: String
    var phone: String
    var email: String

    init(
        id: UUID = UUID(),
        name: String,
        role: String,
        phone: String,
        email: String
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.phone = phone
        self.email = email
    }

    static var empty: CareTeamContact {
        CareTeamContact(name: "", role: "", phone: "", email: "")
    }

    var hasAnyValue: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var displayTitle: String {
        let trimmedRole = role.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedRole.isEmpty ? name : "\(name) · \(trimmedRole)"
    }
}

@Model
final class DailyCheckIn {
    @Attribute(.unique) var id: UUID
    var date: Date
    var painScore: Int
    var lochiaColorRaw: LochiaColor
    var moodScore: Int
    var bleedingLevelRaw: BleedingLevel
    var bleedingColorRaw: BleedingColor
    var moodRaw: Mood
    var phq2Q1: Bool
    var phq2Q2: Bool
    var temperatureF: Double?
    var bloodPressureSystolic: Int?
    var bloodPressureDiastolic: Int?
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
        bloodPressureSystolic: Int? = nil,
        bloodPressureDiastolic: Int? = nil,
        notes: String? = nil,
        consentGiven: Bool = false,
        isLocalOnly: Bool = true
    ) {
        self.id = id
        self.date = date
        self.painScore = painScore
        self.lochiaColorRaw = bleedingColor.legacyLochiaColor
        self.moodScore = mood.legacyMoodScore
        self.bleedingLevelRaw = bleedingLevel
        self.bleedingColorRaw = bleedingColor
        self.moodRaw = mood
        self.phq2Q1 = phq2Q1
        self.phq2Q2 = phq2Q2
        self.temperatureF = temperatureF
        self.bloodPressureSystolic = bloodPressureSystolic
        self.bloodPressureDiastolic = bloodPressureDiastolic
        self.notes = notes
        self.consentGiven = consentGiven
        self.isLocalOnly = isLocalOnly
    }

    var bleedingLevel: BleedingLevel { bleedingLevelRaw }
    var legacyLochiaColor: LochiaColor { lochiaColorRaw }
    var bleedingColor: BleedingColor { bleedingColorRaw }
    var legacyMood: Int { moodScore }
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
    var triggerKey: String
    var sourceRaw: AlertSource
    var resolved: Bool
    var isSensitive: Bool

    init(
        id: UUID = UUID(),
        timestamp: Date,
        level: AlertLevel,
        reason: String,
        triggerKey: String? = nil,
        source: AlertSource = .unknown,
        resolved: Bool = false,
        isSensitive: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.levelRaw = level
        self.reason = reason
        self.triggerKey = triggerKey ?? reason
        self.sourceRaw = source
        self.resolved = resolved
        self.isSensitive = isSensitive
    }

    var level: AlertLevel { levelRaw }
    var source: AlertSource { sourceRaw }
}
