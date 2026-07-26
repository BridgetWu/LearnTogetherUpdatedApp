//
//  LearnTogetherUpdatedApp.swift
//  LearnTogetherUpdated
//
//  Created by Bridget Wu on 2026/7/22.
//

import SwiftUI
import SwiftData

@main
struct LearnTogetherUpdatedApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainMenuView()
        }
        .modelContainer(sharedModelContainer)
    }
}
