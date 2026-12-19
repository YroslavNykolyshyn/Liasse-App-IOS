import Foundation
import Model
import SharedApp

actor FakeBookRepository: BookRepository {
    private let books: [BookData]
    private(set) var deletedBookIDs: [String] = []
    private(set) var toggledFavoriteIDs: [String] = []

    init(books: [BookData] = []) {
        self.books = books
    }

    nonisolated func observeBooks(status: ReadingStatus) -> AsyncStream<[BookData]> {
        let matchingBooks = books.filter { $0.status == status }
        return AsyncStream { continuation in
            continuation.yield(matchingBooks)
            continuation.finish()
        }
    }

    nonisolated func observeBookCount(status: ReadingStatus) -> AsyncStream<Int> {
        let count = books.filter { $0.status == status }.count
        return AsyncStream { continuation in
            continuation.yield(count)
            continuation.finish()
        }
    }

    nonisolated func observeGenres() -> AsyncStream<[BookGenre]> {
        AsyncStream { $0.finish() }
    }

    func book(id: String) async throws -> BookData? {
        books.first { $0.id == id }
    }

    func saveBook(_ book: BookData, coverImageData: Data?) async throws {}

    func deleteBook(id: String) async throws {
        deletedBookIDs.append(id)
    }

    func toggleFavorite(id: String) async throws {
        toggledFavoriteIDs.append(id)
    }

    func addCustomGenre(name: String) async throws -> BookGenre {
        BookGenre(id: name, name: name, isCustom: true)
    }

    func deleteGenre(id: String) async throws {}

    func seedPredefinedGenres() async throws {}
}

struct SilentLogger: AppLogger {
    func debug(_ message: String, tag: String) {}
    func info(_ message: String, tag: String) {}
    func warning(_ message: String, tag: String, error: (any Error)?) {}
    func error(_ message: String, tag: String, error: (any Error)?) {}
}
