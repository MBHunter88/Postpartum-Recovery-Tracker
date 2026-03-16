import Foundation
import SwiftData

enum RecoverySchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            DailyCheckIn.self,
            SymptomEvent.self,
            Alert.self
        ]
    }

    @Model
    final class DailyCheckIn {
        @Attribute(.unique) var id: UUID
        var date: Date
        var painScore: Int
        var bleedingLevelRaw: BleedingLevel
        var lochiaColorRaw: LochiaColor
        var moodScore: Int
        var phq2Q1: Bool
        var phq2Q2: Bool
        var temperatureF: Double?
        var notes: String?

        init(
            id: UUID = UUID(),
            date: Date,
            painScore: Int,
            bleedingLevel: BleedingLevel,
            lochiaColor: LochiaColor,
            moodScore: Int,
            phq2Q1: Bool,
            phq2Q2: Bool,
            temperatureF: Double? = nil,
            notes: String? = nil
        ) {
            self.id = id
            self.date = date
            self.painScore = painScore
            self.bleedingLevelRaw = bleedingLevel
            self.lochiaColorRaw = lochiaColor
            self.moodScore = moodScore
            self.phq2Q1 = phq2Q1
            self.phq2Q2 = phq2Q2
            self.temperatureF = temperatureF
            self.notes = notes
        }
    }

    @Model
    final class SymptomEvent {
        @Attribute(.unique) var id: UUID
        var timestamp: Date
        var typeRaw: SymptomType
        var notes: String?

        init(
            id: UUID = UUID(),
            timestamp: Date,
            type: SymptomType,
            notes: String? = nil
        ) {
            self.id = id
            self.timestamp = timestamp
            self.typeRaw = type
            self.notes = notes
        }
    }

    @Model
    final class Alert {
        @Attribute(.unique) var id: UUID
        var timestamp: Date
        var levelRaw: AlertLevel
        var reason: String
        var resolved: Bool

        init(
            id: UUID = UUID(),
            timestamp: Date,
            level: AlertLevel,
            reason: String,
            resolved: Bool = false
        ) {
            self.id = id
            self.timestamp = timestamp
            self.levelRaw = level
            self.reason = reason
            self.resolved = resolved
        }
    }
}

enum RecoverySchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            AppState.self,
            UserProfile.self,
            DailyCheckIn.self,
            SymptomEvent.self,
            Alert.self
        ]
    }

    @Model
    final class UserProfile {
        @Attribute(.unique) var id: UUID
        var name: String
        var birthDate: Date?
        var deliveryDate: Date?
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
    }
}

enum RecoverySchemaV3: VersionedSchema {
    static let versionIdentifier = Schema.Version(3, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            AppState.self,
            UserProfile.self,
            DailyCheckIn.self,
            SymptomEvent.self,
            Alert.self
        ]
    }
}

enum RecoveryMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [
            RecoverySchemaV1.self,
            RecoverySchemaV2.self,
            RecoverySchemaV3.self
        ]
    }

    static var stages: [MigrationStage] {
        [
            migrateV1toV2,
            migrateV2toV3
        ]
    }

    static let migrateV1toV2 = MigrationStage.custom(
        fromVersion: RecoverySchemaV1.self,
        toVersion: RecoverySchemaV2.self,
        willMigrate: nil,
        didMigrate: { context in
            let checkIns = try context.fetch(FetchDescriptor<DailyCheckIn>())
            for checkIn in checkIns {
                checkIn.bleedingColorRaw = BleedingColor(legacyLochiaColor: checkIn.lochiaColorRaw)
                checkIn.moodRaw = Mood(legacyMoodScore: checkIn.moodScore)
                checkIn.consentGiven = false
                checkIn.isLocalOnly = true
            }

            let symptoms = try context.fetch(FetchDescriptor<SymptomEvent>())
            for symptom in symptoms {
                symptom.isSensitive = false
            }

            let alerts = try context.fetch(FetchDescriptor<Alert>())
            for alert in alerts {
                alert.triggerKey = alert.reason
                alert.sourceRaw = .unknown
                alert.isSensitive = false
            }

            if try context.fetch(FetchDescriptor<AppState>()).isEmpty {
                context.insert(AppState())
            }

            if try context.fetch(FetchDescriptor<UserProfile>()).isEmpty {
                context.insert(UserProfile())
            }

            try context.save()
        }
    )

    static let migrateV2toV3 = MigrationStage.custom(
        fromVersion: RecoverySchemaV2.self,
        toVersion: RecoverySchemaV3.self,
        willMigrate: nil,
        didMigrate: { context in
            let profiles = try context.fetch(FetchDescriptor<UserProfile>())
            for profile in profiles {
                if profile.careTeam.isEmpty {
                    let preferredPrimary = CareTeamContact(
                        name: profile.careTeamPrimaryName,
                        role: profile.careTeamPrimaryRole,
                        phone: profile.careTeamPrimaryPhone,
                        email: profile.careTeamPrimaryEmail
                    )
                    let preferredSecondary = CareTeamContact(
                        name: profile.careTeamSecondaryName,
                        role: profile.careTeamSecondaryRole,
                        phone: profile.careTeamSecondaryPhone,
                        email: profile.careTeamSecondaryEmail
                    )
                    let legacyProvider = CareTeamContact(
                        name: profile.medicalProviderName,
                        role: profile.careTeamPrimaryRole.isEmpty ? "Medical provider" : profile.careTeamPrimaryRole,
                        phone: profile.medicalProviderPhone,
                        email: ""
                    )
                    let legacyDoula = CareTeamContact(
                        name: profile.doulaName,
                        role: profile.careTeamSecondaryRole.isEmpty ? "Doula" : profile.careTeamSecondaryRole,
                        phone: profile.doulaPhone,
                        email: ""
                    )

                    var migratedContacts: [CareTeamContact] = []
                    for contact in [preferredPrimary, preferredSecondary, legacyProvider, legacyDoula] where contact.hasAnyValue {
                        if let duplicateIndex = migratedContacts.firstIndex(where: { existing in
                            existing.name.caseInsensitiveCompare(contact.name) == .orderedSame &&
                            existing.role.caseInsensitiveCompare(contact.role) == .orderedSame &&
                            existing.phone == contact.phone
                        }) {
                            let existing = migratedContacts[duplicateIndex]
                            let preferred = existing.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                                !contact.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? contact
                                : existing
                            migratedContacts[duplicateIndex] = preferred
                        } else {
                            migratedContacts.append(contact)
                        }
                    }

                    profile.careTeam = migratedContacts
                }
            }

            try context.save()
        }
    )
}
