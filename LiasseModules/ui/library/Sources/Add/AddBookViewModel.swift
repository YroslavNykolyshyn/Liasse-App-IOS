import Foundation
import Model
import Observation
import SharedApp

@MainActor
@Observable
final class AddBookViewModel {
    private static let tag = "AddBookViewModel"

    var draft = LibraryBookDraft() {
        didSet {
            validationErrors = draft.revalidated(validationErrors, comparedTo: oldValue)
        }
    }
    var coverImageData: Data?
    var isShowingSaveError = false

    private(set) var genres: [BookGenre] = []
    private(set) var readBookCount = 0
    private(set) var validationErrors: Set<BookValidationError> = []
    private(set) var isSaving = false
    private(set) var didSave = false

    private let repository: any BookRepository
    private let logger: any AppLogger

    init(repository: any BookRepository, logger: any AppLogger) {
        self.repository = repository
        self.logger = logger
    }

    func observeGenres() async {
        for await genres in repository.observeGenres() {
            self.genres = genres
        }
    }

    func observeReadBookCount() async {
        for await count in repository.observeBookCount(status: .alreadyRead) {
            readBookCount = count
        }
    }

    func save() async {
        guard !isSaving else {
            return
        }
        let errors = draft.validationErrors
        guard errors.isEmpty else {
            validationErrors = errors
            return
        }

        isSaving = true
        defer {
            isSaving = false
        }

        let book = draft.applied(to: BookData(title: "", author: "", status: .alreadyRead))
        do {
            try await repository.saveBook(book, coverImageData: coverImageData)
            didSave = true
        } catch {
            logger.error("Failed to save book \(book.id)", tag: Self.tag, error: error)
            isShowingSaveError = true
        }
    }

    func addCustomGenre(named name: String) async {
        do {
            draft.genre = try await repository.addCustomGenre(name: name)
        } catch {
            logger.error("Failed to add custom genre", tag: Self.tag, error: error)
        }
    }

    func deleteCustomGenre(_ genre: BookGenre) async {
        do {
            try await repository.deleteGenre(id: genre.id)
            if draft.genre?.id == genre.id {
                draft.genre = nil
            }
        } catch {
            logger.error("Failed to delete genre \(genre.id)", tag: Self.tag, error: error)
        }
    }
}
