import Database
import Foundation
import Model
import SwiftData
import Testing

@Suite
struct SwiftDataBookRepositoryTests {
    private let container: ModelContainer
    private let coverDirectory: URL
    private let coverStorage: BookCoverStorage
    private let repository: SwiftDataBookRepository

    init() throws {
        container = try LiasseModelContainer.make(inMemory: true)
        coverDirectory = TestData.temporaryDirectory()
        coverStorage = BookCoverStorage(directory: coverDirectory)
        repository = SwiftDataBookRepository(
            modelContainer: container,
            coverStorage: coverStorage,
            logger: SilentLogger(),
            now: { TestData.date }
        )
    }

    // MARK: - Books

    @Test func savesAndReadsBook() async throws {
        let genre = BookGenre(id: BookGenres.scienceFiction, name: "Science Fiction")
        let book = TestData.book(genre: genre)

        try await repository.saveBook(book, coverImageData: nil)

        #expect(try await repository.book(id: book.id) == book)
    }

    @Test func updatesExistingBook() async throws {
        var book = TestData.book()
        try await repository.saveBook(book, coverImageData: nil)

        book.title = "Dune Messiah"
        book.currentPage = 100
        try await repository.saveBook(book, coverImageData: nil)

        #expect(try await repository.book(id: book.id) == book)
        #expect(try entities(BookEntity.self).count == 1)
    }

    @Test func reusesStoredGenreWithSameName() async throws {
        let stored = try await repository.addCustomGenre(name: "Poetry")
        let book = TestData.book(genre: BookGenre(id: "other-id", name: "poetry", isCustom: true))

        try await repository.saveBook(book, coverImageData: nil)

        #expect(try await repository.book(id: book.id)?.genre == stored)
        #expect(try entities(BookGenreEntity.self).count == 1)
    }

    @Test func deletingBookLeavesTombstone() async throws {
        let book = TestData.book()
        try await repository.saveBook(book, coverImageData: nil)

        try await repository.deleteBook(id: book.id)

        #expect(try await repository.book(id: book.id) == nil)
        let entity = try #require(try entities(BookEntity.self).first)
        #expect(entity.deletedAt == TestData.date)
        #expect(entity.isDirty)
    }

    @Test func savingDeletedBookRestoresIt() async throws {
        let book = TestData.book()
        try await repository.saveBook(book, coverImageData: nil)
        try await repository.deleteBook(id: book.id)

        try await repository.saveBook(book, coverImageData: nil)

        #expect(try await repository.book(id: book.id) == book)
    }

    @Test func togglesFavorite() async throws {
        let book = TestData.book()
        try await repository.saveBook(book, coverImageData: nil)

        try await repository.toggleFavorite(id: book.id)
        #expect(try await repository.book(id: book.id)?.isFavorite == true)

        try await repository.toggleFavorite(id: book.id)
        #expect(try await repository.book(id: book.id)?.isFavorite == false)
    }

    // MARK: - Covers

    @Test func savesCoverWithBook() async throws {
        let book = TestData.book()

        try await repository.saveBook(book, coverImageData: try TestData.pngData())

        let coverPath = try #require(try await repository.book(id: book.id)?.coverPath)
        #expect(try coverStorage.read(coverPath) != nil)
    }

    @Test func replacingCoverDeletesOldFile() async throws {
        let book = TestData.book()
        try await repository.saveBook(book, coverImageData: try TestData.pngData())
        let saved = try #require(try await repository.book(id: book.id))
        let oldCoverPath = try #require(saved.coverPath)

        try await repository.saveBook(saved, coverImageData: try TestData.pngData())

        let newCoverPath = try #require(try await repository.book(id: book.id)?.coverPath)
        #expect(newCoverPath != oldCoverPath)
        #expect(try coverStorage.read(oldCoverPath) == nil)
        #expect(try coverStorage.read(newCoverPath) != nil)
    }

    @Test func deletingBookDeletesCover() async throws {
        let book = TestData.book()
        try await repository.saveBook(book, coverImageData: try TestData.pngData())
        let coverPath = try #require(try await repository.book(id: book.id)?.coverPath)

        try await repository.deleteBook(id: book.id)

        #expect(try coverStorage.read(coverPath) == nil)
    }

    @Test func invalidCoverDataSavesNothing() async throws {
        let book = TestData.book()

        await #expect(throws: BookCoverStorageError.invalidImage) {
            try await repository.saveBook(book, coverImageData: Data("not an image".utf8))
        }
        #expect(try await repository.book(id: book.id) == nil)
    }

    // MARK: - Genres

    @Test func addsCustomGenreTrimmed() async throws {
        let genre = try await repository.addCustomGenre(name: "  Poetry  ")

        #expect(genre.name == "Poetry")
        #expect(genre.isCustom)
    }

    @Test func addingExistingGenreNameReturnsStoredGenre() async throws {
        let first = try await repository.addCustomGenre(name: "Poetry")

        let second = try await repository.addCustomGenre(name: "POETRY")

        #expect(second == first)
    }

    @Test func addingDeletedGenreNameRestoresIt() async throws {
        let genre = try await repository.addCustomGenre(name: "Poetry")
        try await repository.deleteGenre(id: genre.id)

        let restored = try await repository.addCustomGenre(name: "Poetry")

        #expect(restored == genre)
        #expect(try await firstValue(of: repository.observeGenres()) == [genre])
    }

    @Test func emptyGenreNameThrows() async throws {
        await #expect(throws: BookRepositoryError.emptyGenreName) {
            try await repository.addCustomGenre(name: "   ")
        }
    }

    @Test func deletingGenreClearsItFromBooks() async throws {
        let genre = try await repository.addCustomGenre(name: "Poetry")
        let book = TestData.book(genre: genre)
        try await repository.saveBook(book, coverImageData: nil)

        try await repository.deleteGenre(id: genre.id)

        #expect(try await repository.book(id: book.id)?.genre == nil)
        #expect(try await firstValue(of: repository.observeGenres()).isEmpty)
    }

    @Test func seedsPredefinedGenresInOrder() async throws {
        try await repository.seedPredefinedGenres()
        try await repository.seedPredefinedGenres()

        #expect(try await firstValue(of: repository.observeGenres()) == BookGenres.predefined)
    }

    @Test func seedingMergesCustomGenreWithBuiltInName() async throws {
        let custom = try await repository.addCustomGenre(name: "fantasy")
        let book = TestData.book(genre: custom)
        try await repository.saveBook(book, coverImageData: nil)

        try await repository.seedPredefinedGenres()

        #expect(try await repository.book(id: book.id)?.genre?.id == BookGenres.fantasy)
        #expect(try await firstValue(of: repository.observeGenres()) == BookGenres.predefined)
    }

    @Test func listsPredefinedGenresBeforeCustomOnes() async throws {
        try await repository.seedPredefinedGenres()
        let zine = try await repository.addCustomGenre(name: "Zine")
        let anthology = try await repository.addCustomGenre(name: "anthology")

        let genres = try await firstValue(of: repository.observeGenres())

        #expect(genres == BookGenres.predefined + [anthology, zine])
    }

    // MARK: - Observing

    @Test func observedBooksUpdateAfterSave() async throws {
        var updates = repository.observeBooks(status: .reading).makeAsyncIterator()
        let initial = await updates.next()
        #expect(initial == [])

        let book = TestData.book(status: .reading)
        try await repository.saveBook(book, coverImageData: nil)

        let updated = await updates.next()
        #expect(updated == [book])
    }

    @Test func observedBooksSkipOtherStatusesAndDeletedBooks() async throws {
        let reading = TestData.book(title: "A", status: .reading)
        let toRead = TestData.book(title: "B", status: .toRead)
        let deleted = TestData.book(title: "C", status: .reading)
        try await repository.saveBook(reading, coverImageData: nil)
        try await repository.saveBook(toRead, coverImageData: nil)
        try await repository.saveBook(deleted, coverImageData: nil)
        try await repository.deleteBook(id: deleted.id)

        #expect(try await firstValue(of: repository.observeBooks(status: .reading)) == [reading])
        #expect(try await firstValue(of: repository.observeBookCount(status: .reading)) == 1)
    }

    // MARK: - Helpers

    private func entities<Entity: PersistentModel>(_ type: Entity.Type) throws -> [Entity] {
        try ModelContext(container).fetch(FetchDescriptor<Entity>())
    }

    private func firstValue<Value>(of stream: AsyncStream<Value>) async throws -> Value {
        var iterator = stream.makeAsyncIterator()
        let value = await iterator.next()
        return try #require(value)
    }
}
