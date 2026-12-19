import Database
import Foundation
import SharedApp
import SwiftData

public actor SwiftDataBookRepository: BookRepository, ModelActor {
    private static let tag = "BookRepository"

    public nonisolated let modelExecutor: any ModelExecutor
    public nonisolated let modelContainer: ModelContainer

    private let coverStorage: BookCoverStorage
    private let logger: any AppLogger
    private let now: @Sendable () -> Date
    private var observers: [UUID: AsyncStream<Void>.Continuation] = [:]

    public init(
        modelContainer: ModelContainer,
        coverStorage: BookCoverStorage = BookCoverStorage(),
        logger: any AppLogger,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.modelContainer = modelContainer
        self.coverStorage = coverStorage
        self.logger = logger
        self.now = now
    }

    // MARK: - Observing

    public nonisolated func observeBooks(status: ReadingStatus) -> AsyncStream<[BookData]> {
        observe { repository in
            try repository.fetchBooks(status: status)
        }
    }

    public nonisolated func observeBookCount(status: ReadingStatus) -> AsyncStream<Int> {
        observe { repository in
            try repository.fetchBookCount(status: status)
        }
    }

    public nonisolated func observeGenres() -> AsyncStream<[BookGenre]> {
        observe { repository in
            try repository.fetchGenres()
        }
    }

    // MARK: - Books

    public func book(id: String) throws -> BookData? {
        guard let entity = try bookEntity(id: id), entity.deletedAt == nil else {
            return nil
        }
        return entity.toDomain()
    }

    public func saveBook(_ book: BookData, coverImageData: Data?) throws {
        let date = now()
        let existing = try bookEntity(id: book.id)
        let oldCoverPath = existing?.coverPath ?? book.coverPath
        let newCoverPath = try coverImageData.map { try coverStorage.save($0) }
        let coverPath = newCoverPath ?? book.coverPath

        do {
            let genre = try ensureGenre(book.genre, at: date)
            let entity = existing ?? insertBookEntity(for: book, at: date)
            let keepsUploadedCover = existing?.coverPath == coverPath
            entity.apply(book, coverPath: coverPath, genre: genre)
            if !keepsUploadedCover {
                entity.coverObjectPath = nil
            }
            entity.deletedAt = nil
            entity.markChanged(at: date)
            try modelContext.save()
        } catch {
            modelContext.rollback()
            if let newCoverPath {
                deleteCover(newCoverPath)
            }
            logger.error("Failed to save book \(book.id)", tag: Self.tag, error: error)
            throw error
        }

        if let newCoverPath, let oldCoverPath, oldCoverPath != newCoverPath {
            deleteCover(oldCoverPath)
        }
        logger.info("Saved book \(book.id)", tag: Self.tag)
        notifyObservers()
    }

    public func deleteBook(id: String) throws {
        guard let entity = try bookEntity(id: id), entity.deletedAt == nil else {
            return
        }
        let date = now()
        let coverPath = entity.coverPath
        entity.deletedAt = date
        entity.coverPath = nil
        entity.markChanged(at: date)
        try modelContext.save()

        if let coverPath {
            deleteCover(coverPath)
        }
        logger.info("Deleted book \(id)", tag: Self.tag)
        notifyObservers()
    }

    public func toggleFavorite(id: String) throws {
        guard let entity = try bookEntity(id: id), entity.deletedAt == nil else {
            return
        }
        entity.isFavorite.toggle()
        entity.markChanged(at: now())
        try modelContext.save()
        notifyObservers()
    }

    // MARK: - Genres

    public func addCustomGenre(name: String) throws -> BookGenre {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedName.isEmpty else {
            throw BookRepositoryError.emptyGenreName
        }
        let date = now()

        if let existing = try genreEntity(named: normalizedName) {
            if existing.deletedAt != nil {
                existing.deletedAt = nil
                existing.markChanged(at: date)
                try modelContext.save()
                notifyObservers()
            }
            return existing.toDomain()
        }

        let genre = BookGenre(id: UUID().uuidString, name: normalizedName, isCustom: true)
        modelContext.insert(BookGenreEntity(id: genre.id, name: genre.name, isCustom: true, updatedAt: date))
        try modelContext.save()
        logger.info("Added custom genre \(genre.id)", tag: Self.tag)
        notifyObservers()
        return genre
    }

    public func deleteGenre(id: String) throws {
        guard let genre = try genreEntity(id: id), genre.deletedAt == nil else {
            return
        }
        let date = now()
        for book in Array(genre.books) {
            book.genre = nil
            book.markChanged(at: date)
        }
        genre.deletedAt = date
        genre.markChanged(at: date)
        try modelContext.save()
        logger.info("Deleted genre \(id)", tag: Self.tag)
        notifyObservers()
    }

    public func seedPredefinedGenres() throws {
        let date = now()
        let storedGenres = try modelContext.fetch(FetchDescriptor<BookGenreEntity>())
        let predefinedIDs = Set(BookGenres.predefined.map(\.id))

        for genre in BookGenres.predefined {
            let existing = storedGenres.first { $0.id == genre.id }
            let duplicate = storedGenres.first { stored in
                stored.id != genre.id && stored.name.caseInsensitiveCompare(genre.name) == .orderedSame
            }

            if let duplicate {
                duplicate.name = "\(duplicate.name) (\(duplicate.id))"
                duplicate.markChanged(at: date)
            }

            let builtIn: BookGenreEntity
            if let existing {
                if existing.name != genre.name || existing.isCustom || existing.deletedAt != nil {
                    existing.name = genre.name
                    existing.isCustom = false
                    existing.deletedAt = nil
                    existing.markChanged(at: date)
                }
                builtIn = existing
            } else {
                builtIn = BookGenreEntity(id: genre.id, name: genre.name, isCustom: false, updatedAt: date)
                modelContext.insert(builtIn)
            }

            if let duplicate {
                for book in Array(duplicate.books) {
                    book.genre = builtIn
                    book.markChanged(at: date)
                }
                duplicate.deletedAt = date
                duplicate.markChanged(at: date)
            }
        }

        for stored in storedGenres where !predefinedIDs.contains(stored.id) && !stored.isCustom {
            stored.isCustom = true
            stored.markChanged(at: date)
        }

        guard modelContext.hasChanges else {
            return
        }
        try modelContext.save()
        logger.info("Seeded predefined genres", tag: Self.tag)
        notifyObservers()
    }

    // MARK: - Fetching

    private func fetchBooks(status: ReadingStatus) throws -> [BookData] {
        let storedStatus = status.rawValue
        let descriptor = FetchDescriptor<BookEntity>(
            predicate: #Predicate { $0.status == storedStatus && $0.deletedAt == nil },
            sortBy: [SortDescriptor(\.title)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    private func fetchBookCount(status: ReadingStatus) throws -> Int {
        let storedStatus = status.rawValue
        let descriptor = FetchDescriptor<BookEntity>(
            predicate: #Predicate { $0.status == storedStatus && $0.deletedAt == nil }
        )
        return try modelContext.fetchCount(descriptor)
    }

    private func fetchGenres() throws -> [BookGenre] {
        let descriptor = FetchDescriptor<BookGenreEntity>(
            predicate: #Predicate { $0.deletedAt == nil }
        )
        return BookGenres.sorted(try modelContext.fetch(descriptor).map { $0.toDomain() })
    }

    private func bookEntity(id: String) throws -> BookEntity? {
        var descriptor = FetchDescriptor<BookEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    private func genreEntity(id: String) throws -> BookGenreEntity? {
        var descriptor = FetchDescriptor<BookGenreEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    private func genreEntity(named name: String) throws -> BookGenreEntity? {
        try modelContext.fetch(FetchDescriptor<BookGenreEntity>()).first { stored in
            stored.name.caseInsensitiveCompare(name) == .orderedSame
        }
    }

    // MARK: - Writing helpers

    private func ensureGenre(_ genre: BookGenre?, at date: Date) throws -> BookGenreEntity? {
        guard let genre else {
            return nil
        }
        if let stored = try genreEntity(id: genre.id) ?? genreEntity(named: genre.name) {
            if stored.deletedAt != nil {
                stored.deletedAt = nil
                stored.markChanged(at: date)
            }
            return stored
        }
        let entity = BookGenreEntity(id: genre.id, name: genre.name, isCustom: genre.isCustom, updatedAt: date)
        modelContext.insert(entity)
        return entity
    }

    private func insertBookEntity(for book: BookData, at date: Date) -> BookEntity {
        let entity = BookEntity(
            id: book.id,
            title: book.title,
            author: book.author,
            status: book.status.rawValue,
            updatedAt: date
        )
        modelContext.insert(entity)
        return entity
    }

    private func deleteCover(_ path: String) {
        do {
            try coverStorage.delete(path)
        } catch {
            logger.warning("Failed to delete cover file", tag: Self.tag, error: error)
        }
    }

    // MARK: - Change notifications

    private nonisolated func observe<Value: Sendable>(
        _ fetch: @escaping @Sendable (isolated SwiftDataBookRepository) throws -> Value
    ) -> AsyncStream<Value> {
        AsyncStream { continuation in
            let task = Task {
                let changes = await self.makeChangeStream()
                await self.emit(fetch, to: continuation)
                for await _ in changes {
                    await self.emit(fetch, to: continuation)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private func emit<Value: Sendable>(
        _ fetch: @Sendable (isolated SwiftDataBookRepository) throws -> Value,
        to continuation: AsyncStream<Value>.Continuation
    ) {
        do {
            continuation.yield(try fetch(self))
        } catch {
            logger.error("Failed to read books", tag: Self.tag, error: error)
        }
    }

    private func makeChangeStream() -> AsyncStream<Void> {
        let id = UUID()
        let (stream, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
        continuation.onTermination = { [weak self] _ in
            guard let self else {
                return
            }
            Task {
                await self.removeObserver(id)
            }
        }
        observers[id] = continuation
        return stream
    }

    private func removeObserver(_ id: UUID) {
        observers[id] = nil
    }

    private func notifyObservers() {
        for continuation in observers.values {
            continuation.yield()
        }
    }
}
