//
//  ContentView.swift
//  Postpartum Recovery Tracker
//
//  Created by Michelle Hunter on 3/12/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]
    @Query private var appStates: [AppState]

    var body: some View {
        NavigationStack {
            if shouldShowOnboarding {
                OnboardingFlowView()
            } else {
                WelcomeView()
            }
        }
    }

    private var hasPersistedAgreement: Bool {
        guard let state = sharedAppState else { return false }

        return state.hasAcceptedMedicalDisclaimer &&
            state.hasAcceptedPrivacyPolicy &&
            state.hasAcceptedLiabilityWaiver
    }

    private var hasCompletedProfilePrompt: Bool {
        sharedAppState?.hasCompletedProfilePrompt ?? false
    }

    private var shouldShowOnboarding: Bool {
        !hasPersistedAgreement || (profiles.isEmpty && !hasCompletedProfilePrompt)
    }

    private var sharedAppState: AppState? {
        appStates.first(where: { $0.id == AppState.sharedID }) ?? appStates.first
    }
}

#Preview {
    NavigationStack {
        ContentView()
    }
    .modelContainer(PersistenceController.inMemory())
}
