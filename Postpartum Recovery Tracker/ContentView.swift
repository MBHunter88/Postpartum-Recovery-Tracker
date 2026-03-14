//
//  ContentView.swift
//  Postpartum Recovery Tracker
//
//  Created by Michelle Hunter on 3/12/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var appStates: [AppState]

    var body: some View {
        NavigationStack {
            if hasAcceptedMedicalDisclaimer {
                WelcomeView()
            } else {
                MedicalDisclaimerView()
            }
        }
    }

    private var hasAcceptedMedicalDisclaimer: Bool {
        sharedAppState?.hasAcceptedMedicalDisclaimer ?? false
    }

    private var sharedAppState: AppState? {
        appStates.first(where: { $0.id == AppState.sharedID }) ?? appStates.first
    }
}

#Preview {
    let schema = Schema([
        AppState.self,
        DailyCheckIn.self,
        SymptomEvent.self,
        Alert.self
    ])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])

    NavigationStack {
        ContentView()
    }
    .modelContainer(container)
}
