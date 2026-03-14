//
//  Postpartum_Recovery_TrackerApp.swift
//  Postpartum Recovery Tracker
//
//  Created by Michelle Hunter on 3/12/26.
//

import SwiftUI
import SwiftData

@main
struct Postpartum_Recovery_TrackerApp: App {
    private let transientModelContainer: ModelContainer = {
        let schema = Schema([
            AppState.self,
            DailyCheckIn.self,
            SymptomEvent.self,
            Alert.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create in-memory ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(transientModelContainer)
        }
    }
}
