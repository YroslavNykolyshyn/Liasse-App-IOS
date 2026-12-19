import Foundation

public protocol BookRepository: Sendable {
    func observeBooks(status: ReadingStatus) -> AsyncStream<[BookData]>
    func observeBookCount(status: ReadingStatus) -> AsyncStream<Int>
    func observeGenres() -> AsyncStream<[BookGenre]>

    func book(id: String) async throws -> BookData?
    func saveBook(_ book: BookData, coverImageData: Data?) async throws
    func deleteBook(id: String) async throws
    func toggleFavorite(id: String) async throws

    func addCustomGenre(name: String) async throws -> BookGenre
    func deleteGenre(id: String) async throws
    func seedPredefinedGenres() async throws
}

public enum BookRepositoryError: Error, Equatable {
    case emptyGenreName
    case unavailable
}
