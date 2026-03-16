import Foundation
import SwiftData

@Model
final class AppState {
    static let sharedID: UUID = UUID(uuidString: "6E67D18C-52BA-4B08-B74D-D0B1021A4F5F") ?? UUID()

    @Attribute(.unique) var id: UUID
    var hasAcceptedMedicalDisclaimer: Bool
    var isLocalOnlyStorage: Bool
    var lastOnboardedVersion: String?
    var hasCompletedProfilePrompt: Bool

    var hasAcceptedPrivacyPolicy: Bool
    var hasAcceptedLiabilityWaiver: Bool
    var hasConsentedToTracking: Bool
    var remindersEnabled: Bool
    var reminderHour: Int
    var reminderMinute: Int

    init(
        id: UUID = AppState.sharedID,
        hasAcceptedMedicalDisclaimer: Bool = false,
        isLocalOnlyStorage: Bool = true,
        lastOnboardedVersion: String? = nil,
        hasCompletedProfilePrompt: Bool = false,
        hasAcceptedPrivacyPolicy: Bool = false,
        hasAcceptedLiabilityWaiver: Bool = false,
        hasConsentedToTracking: Bool = false,
        remindersEnabled: Bool = false,
        reminderHour: Int = 9,
        reminderMinute: Int = 0
    ) {
        self.id = id
        self.hasAcceptedMedicalDisclaimer = hasAcceptedMedicalDisclaimer
        self.isLocalOnlyStorage = isLocalOnlyStorage
        self.lastOnboardedVersion = lastOnboardedVersion
        self.hasCompletedProfilePrompt = hasCompletedProfilePrompt
        self.hasAcceptedPrivacyPolicy = hasAcceptedPrivacyPolicy
        self.hasAcceptedLiabilityWaiver = hasAcceptedLiabilityWaiver
        self.hasConsentedToTracking = hasConsentedToTracking
        self.remindersEnabled = remindersEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }
}
