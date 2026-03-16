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
    private let modelContainer: ModelContainer

    init() {
        modelContainer = AppLaunchConfigurator.makeContainer()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .tint(AppTheme.primary)
        }
    }
}
