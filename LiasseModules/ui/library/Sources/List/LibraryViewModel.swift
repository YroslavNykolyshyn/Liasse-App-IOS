import Model
import Observation
import SharedApp

@MainActor
@Observable
final class LibraryViewModel {
    private static let tag = "LibraryViewModel"

    private(set) var books: [BookData] = []
    private(set) var isLoading = true
    var searchQuery = ""
    var bookPendingDeletion: BookData?

    private let repository: any BookRepository
    private let logger: any AppLogger

    init(repository: any BookRepository, logger: any AppLogger) {
        self.repository = repository
        self.logger = logger
    }

    var visibleBooks: [BookData] {
        let matchingBooks = books.filter { $0.matches(searchQuery: searchQuery) }
        return matchingBooks.filter(\.isFavorite) + matchingBooks.filter { !$0.isFavorite }
    }

    func observeBooks() async {
        for await books in repository.observeBooks(status: .alreadyRead) {
            self.books = books
            isLoading = false
        }
        isLoading = false
    }

    func toggleFavorite(_ book: BookData) async {
        do {
            try await repository.toggleFavorite(id: book.id)
        } catch {
            logger.error("Failed to toggle favorite for book \(book.id)", tag: Self.tag, error: error)
        }
    }

    func requestDeletion(of book: BookData) {
        bookPendingDeletion = book
    }

    func deletePendingBook() async {
        guard let book = bookPendingDeletion else {
            return
        }
        bookPendingDeletion = nil
        do {
            try await repository.deleteBook(id: book.id)
        } catch {
            logger.error("Failed to delete book \(book.id)", tag: Self.tag, error: error)
        }
    }
}
