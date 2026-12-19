import Database
import SharedApp

public extension SwiftDataBookRepository {
    static func makePersistent(logger: any AppLogger) throws -> SwiftDataBookRepository {
        SwiftDataBookRepository(modelContainer: try LiasseModelContainer.make(), logger: logger)
    }
}
