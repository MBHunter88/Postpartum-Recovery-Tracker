import Foundation
import SwiftData

enum PersistenceController {
    static let currentSchema = Schema(versionedSchema: RecoverySchemaV3.self)

    static let shared: ModelContainer = {
        makeContainer()
    }()

    static func inMemory() -> ModelContainer {
        makeContainer(isStoredInMemoryOnly: true)
    }

    static func makeContainer(
        isStoredInMemoryOnly: Bool = false,
        url: URL? = nil
    ) -> ModelContainer {
        let configuration: ModelConfiguration
        if let url {
            configuration = ModelConfiguration(schema: currentSchema, url: url)
        } else {
            configuration = ModelConfiguration(schema: currentSchema, isStoredInMemoryOnly: isStoredInMemoryOnly)
        }

        do {
            return try ModelContainer(
                for: currentSchema,
                migrationPlan: RecoveryMigrationPlan.self,
                configurations: [configuration]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
