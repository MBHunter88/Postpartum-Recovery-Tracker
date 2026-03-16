import Foundation
import SwiftData

enum AppLaunchConfigurator {
    static func makeContainer() -> ModelContainer {
        let arguments = ProcessInfo.processInfo.arguments
        let container = arguments.contains("UITESTS") ? PersistenceController.inMemory() : PersistenceController.shared

        if arguments.contains("UITEST_SKIP_ONBOARDING") {
            seedReturningUserIfNeeded(in: container)
        }

        return container
    }

    private static func seedReturningUserIfNeeded(in container: ModelContainer) {
        let context = ModelContext(container)

        let existingState = (try? context.fetch(FetchDescriptor<AppState>()).first)
        let existingProfile = (try? context.fetch(FetchDescriptor<UserProfile>()).first)

        let state = existingState ?? AppState(id: AppState.sharedID)
        if existingState == nil {
            context.insert(state)
        }
        state.hasAcceptedMedicalDisclaimer = true
        state.hasAcceptedPrivacyPolicy = true
        state.hasAcceptedLiabilityWaiver = true
        state.hasCompletedProfilePrompt = true

        let profile = existingProfile ?? UserProfile()
        if existingProfile == nil {
            context.insert(profile)
        }
        profile.name = "Alex"

        try? context.save()
    }
}
