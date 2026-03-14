import Foundation
import SwiftData

@Model
final class AppState {
    static let sharedID: UUID = UUID(uuidString: "6E67D18C-52BA-4B08-B74D-D0B1021A4F5F") ?? UUID()

    @Attribute(.unique) var id: UUID
    var hasAcceptedMedicalDisclaimer: Bool
    var isLocalOnlyStorage: Bool
    var lastOnboardedVersion: String?

    var hasAcceptedPrivacyPolicy: Bool
    var hasConsentedToTracking: Bool

    init(
        id: UUID = AppState.sharedID,
        hasAcceptedMedicalDisclaimer: Bool = false,
        isLocalOnlyStorage: Bool = true,
        lastOnboardedVersion: String? = nil,
        hasAcceptedPrivacyPolicy: Bool = false,
        hasConsentedToTracking: Bool = false
    ) {
        self.id = id
        self.hasAcceptedMedicalDisclaimer = hasAcceptedMedicalDisclaimer
        self.isLocalOnlyStorage = isLocalOnlyStorage
        self.lastOnboardedVersion = lastOnboardedVersion
        self.hasAcceptedPrivacyPolicy = hasAcceptedPrivacyPolicy
        self.hasConsentedToTracking = hasConsentedToTracking
    }
}
