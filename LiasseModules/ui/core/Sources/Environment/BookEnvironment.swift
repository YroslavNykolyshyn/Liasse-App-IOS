import Model
import SharedApp
import SwiftUI

public extension EnvironmentValues {
    @Entry var bookRepository: any BookRepository = UnavailableBookRepository()
    @Entry var bookCoverStorage = BookCoverStorage()
    @Entry var appLogger: any AppLogger = OSLogLogger()
}

struct UnavailableBookRepository: BookRepository {
    func observeBooks(status: ReadingStatus) -> AsyncStream<[BookData]> {
        AsyncStream { $0.finish() }
    }

    func observeBookCount(status: ReadingStatus) -> AsyncStream<Int> {
        AsyncStream { $0.finish() }
    }

    func observeGenres() -> AsyncStream<[BookGenre]> {
        AsyncStream { $0.finish() }
    }

    func book(id: String) async throws -> BookData? {
        throw BookRepositoryError.unavailable
    }

    func saveBook(_ book: BookData, coverImageData: Data?) async throws {
        throw BookRepositoryError.unavailable
    }

    func deleteBook(id: String) async throws {
        throw BookRepositoryError.unavailable
    }

    func toggleFavorite(id: String) async throws {
        throw BookRepositoryError.unavailable
    }

    func addCustomGenre(name: String) async throws -> BookGenre {
        throw BookRepositoryError.unavailable
    }

    func deleteGenre(id: String) async throws {
        throw BookRepositoryError.unavailable
    }

    func seedPredefinedGenres() async throws {
        throw BookRepositoryError.unavailable
    }
}
