import Foundation
import Model
import Testing
@testable import UILibrary

@MainActor
@Suite
struct AddBookViewModelTests {
    private func makeViewModel(
        books: [BookData] = [],
        genres: [BookGenre] = [],
        failsToSave: Bool = false
    ) -> (AddBookViewModel, FakeBookRepository) {
        let repository = FakeBookRepository(books: books, genres: genres, failsToSave: failsToSave)
        return (AddBookViewModel(repository: repository, logger: SilentLogger()), repository)
    }

    private func fillValidDraft(_ viewModel: AddBookViewModel) {
        viewModel.draft.title = "  Dune "
        viewModel.draft.author = " Frank Herbert"
        viewModel.draft.totalPages = "412"
    }

    @Test func savesAlreadyReadBookFromDraft() async throws {
        let (viewModel, repository) = makeViewModel()
        let genre = BookGenre(id: BookGenres.scienceFiction, name: "Science Fiction")
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        fillValidDraft(viewModel)
        viewModel.draft.genre = genre
        viewModel.draft.rating = 4
        viewModel.draft.startedDate = date
        viewModel.draft.finishedDate = date
        viewModel.draft.summary = " Spice "
        viewModel.coverImageData = Data([1, 2, 3])

        await viewModel.save()

        let saved = try #require(await repository.savedBooks.first)
        #expect(saved.title == "Dune")
        #expect(saved.author == "Frank Herbert")
        #expect(saved.status == .alreadyRead)
        #expect(saved.genre == genre)
        #expect(saved.rating == 4)
        #expect(saved.startedDate == date)
        #expect(saved.finishedDate == date)
        #expect(saved.totalPages == 412)
        #expect(saved.summary == "Spice")
        #expect(saved.note == nil)
        #expect(await repository.savedCoverData == [Data([1, 2, 3])])
        #expect(viewModel.didSave)
        #expect(!viewModel.isSaving)
    }

    @Test func noRatingSavesNil() async throws {
        let (viewModel, repository) = makeViewModel()
        fillValidDraft(viewModel)

        await viewModel.save()

        let saved = try #require(await repository.savedBooks.first)
        #expect(saved.rating == nil)
    }

    @Test func invalidDraftShowsErrorsAndSavesNothing() async {
        let (viewModel, repository) = makeViewModel()

        await viewModel.save()

        #expect(viewModel.validationErrors == [.titleRequired, .authorRequired, .invalidTotalPages])
        #expect(await repository.savedBooks.isEmpty)
        #expect(!viewModel.didSave)
    }

    @Test func editingFieldRevalidatesOnlyThatField() {
        let (viewModel, _) = makeViewModel()

        viewModel.draft.title = "A"
        #expect(viewModel.validationErrors == [.titleTooShort])

        viewModel.draft.title = "Dune"
        #expect(viewModel.validationErrors.isEmpty)
    }

    @Test func failedSaveShowsErrorAndStaysOpen() async {
        let (viewModel, _) = makeViewModel(failsToSave: true)
        fillValidDraft(viewModel)

        await viewModel.save()

        #expect(viewModel.isShowingSaveError)
        #expect(!viewModel.didSave)
        #expect(!viewModel.isSaving)
    }

    @Test func observesGenresAndReadBookCount() async {
        let genres = BookGenres.predefined
        let books = [
            BookData(title: "Dune", author: "Frank Herbert"),
            BookData(title: "Emma", author: "Jane Austen"),
            BookData(title: "Ulysses", author: "James Joyce", status: .reading)
        ]
        let (viewModel, _) = makeViewModel(books: books, genres: genres)

        await viewModel.observeGenres()
        await viewModel.observeReadBookCount()

        #expect(viewModel.genres == genres)
        #expect(viewModel.readBookCount == 2)
    }

    @Test func addingCustomGenreSelectsIt() async {
        let (viewModel, _) = makeViewModel()

        await viewModel.addCustomGenre(named: "Poetry")

        #expect(viewModel.draft.genre == BookGenre(id: "Poetry", name: "Poetry", isCustom: true))
    }

    @Test func deletingSelectedGenreClearsSelection() async {
        let poetry = BookGenre(id: "poetry", name: "Poetry", isCustom: true)
        let (viewModel, repository) = makeViewModel()
        viewModel.draft.genre = poetry

        await viewModel.deleteCustomGenre(poetry)

        #expect(viewModel.draft.genre == nil)
        #expect(await repository.deletedGenreIDs == ["poetry"])
    }

    @Test func deletingOtherGenreKeepsSelection() async {
        let poetry = BookGenre(id: "poetry", name: "Poetry", isCustom: true)
        let zine = BookGenre(id: "zine", name: "Zine", isCustom: true)
        let (viewModel, _) = makeViewModel()
        viewModel.draft.genre = poetry

        await viewModel.deleteCustomGenre(zine)

        #expect(viewModel.draft.genre == poetry)
    }
}
