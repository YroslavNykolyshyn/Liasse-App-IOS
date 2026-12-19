import Model
import SharedApp
import SwiftUI
import UICore

@main
struct LiasseApp: App {
    private static let tag = "LiasseApp"

    private let logger: any AppLogger
    private let bookRepository: any BookRepository

    init() {
        let logger = OSLogLogger()
        do {
            bookRepository = try SwiftDataBookRepository.makePersistent(logger: logger)
        } catch {
            logger.error("Failed to open the book database", tag: Self.tag, error: error)
            fatalError("Failed to open the book database: \(error)")
        }
        self.logger = logger
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.bookRepository, bookRepository)
                .environment(\.appLogger, logger)
                .task {
                    await seedGenres()
                }
        }
    }

    private func seedGenres() async {
        do {
            try await bookRepository.seedPredefinedGenres()
        } catch {
            logger.error("Failed to seed genres", tag: Self.tag, error: error)
        }
    }
}
