import Foundation
import Model
import SharedApp

struct FakeRepositoryError: Error {}

actor FakeBookRepository: BookRepository {
    private let books: [BookData]
    private let genres: [BookGenre]
    private let failsToSave: Bool
    private(set) var savedBooks: [BookData] = []
    private(set) var savedCoverData: [Data?] = []
    private(set) var deletedBookIDs: [String] = []
    private(set) var toggledFavoriteIDs: [String] = []
    private(set) var deletedGenreIDs: [String] = []

    init(books: [BookData] = [], genres: [BookGenre] = [], failsToSave: Bool = false) {
        self.books = books
        self.genres = genres
        self.failsToSave = failsToSave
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
        let genres = self.genres
        return AsyncStream { continuation in
            continuation.yield(genres)
            continuation.finish()
        }
    }

    func book(id: String) async throws -> BookData? {
        books.first { $0.id == id }
    }

    func saveBook(_ book: BookData, coverImageData: Data?) async throws {
        if failsToSave {
            throw FakeRepositoryError()
        }
        savedBooks.append(book)
        savedCoverData.append(coverImageData)
    }

    func deleteBook(id: String) async throws {
        deletedBookIDs.append(id)
    }

    func toggleFavorite(id: String) async throws {
        toggledFavoriteIDs.append(id)
    }

    func addCustomGenre(name: String) async throws -> BookGenre {
        BookGenre(id: name, name: name, isCustom: true)
    }

    func deleteGenre(id: String) async throws {
        deletedGenreIDs.append(id)
    }

    func seedPredefinedGenres() async throws {}
}

struct SilentLogger: AppLogger {
    func debug(_ message: String, tag: String) {}
    func info(_ message: String, tag: String) {}
    func warning(_ message: String, tag: String, error: (any Error)?) {}
    func error(_ message: String, tag: String, error: (any Error)?) {}
}
