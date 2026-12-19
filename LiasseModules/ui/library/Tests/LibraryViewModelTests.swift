import Model
import Testing
@testable import UILibrary

@MainActor
@Suite
struct LibraryViewModelTests {
    private let dune = BookData(
        id: "dune",
        title: "Dune",
        author: "Frank Herbert",
        summary: "Desert planet",
        note: "Spice"
    )
    private let emma = BookData(id: "emma", title: "Emma", author: "Jane Austen", isFavorite: true)
    private let reading = BookData(id: "reading", title: "Ulysses", author: "James Joyce", status: .reading)

    private func makeViewModel(books: [BookData]) -> (LibraryViewModel, FakeBookRepository) {
        let repository = FakeBookRepository(books: books)
        return (LibraryViewModel(repository: repository, logger: SilentLogger()), repository)
    }

    @Test func showsOnlyAlreadyReadBooks() async {
        let (viewModel, _) = makeViewModel(books: [dune, reading])

        await viewModel.observeBooks()

        #expect(viewModel.books == [dune])
        #expect(!viewModel.isLoading)
    }

    @Test func listsFavoritesFirst() async {
        let (viewModel, _) = makeViewModel(books: [dune, emma])

        await viewModel.observeBooks()

        #expect(viewModel.visibleBooks == [emma, dune])
    }

    @Test(arguments: ["dune", "HERBERT", "desert", "spice", "  dune  "])
    func searchMatchesTitleAuthorSummaryAndNote(query: String) async {
        let (viewModel, _) = makeViewModel(books: [dune, emma])
        await viewModel.observeBooks()

        viewModel.searchQuery = query

        #expect(viewModel.visibleBooks == [dune])
    }

    @Test func blankSearchShowsAllBooks() async {
        let (viewModel, _) = makeViewModel(books: [dune, emma])
        await viewModel.observeBooks()

        viewModel.searchQuery = "   "

        #expect(viewModel.visibleBooks.count == 2)
    }

    @Test func searchWithoutMatchesShowsNothing() async {
        let (viewModel, _) = makeViewModel(books: [dune, emma])
        await viewModel.observeBooks()

        viewModel.searchQuery = "Tolstoy"

        #expect(viewModel.visibleBooks.isEmpty)
    }

    @Test func togglesFavorite() async {
        let (viewModel, repository) = makeViewModel(books: [dune])

        await viewModel.toggleFavorite(dune)

        #expect(await repository.toggledFavoriteIDs == ["dune"])
    }

    @Test func deletesOnlyAfterConfirmation() async {
        let (viewModel, repository) = makeViewModel(books: [dune])

        viewModel.requestDeletion(of: dune)
        #expect(viewModel.bookPendingDeletion == dune)
        #expect(await repository.deletedBookIDs.isEmpty)

        await viewModel.deletePendingBook()

        #expect(await repository.deletedBookIDs == ["dune"])
        #expect(viewModel.bookPendingDeletion == nil)
    }

    @Test func cancellingDeletionDeletesNothing() async {
        let (viewModel, repository) = makeViewModel(books: [dune])

        viewModel.requestDeletion(of: dune)
        viewModel.bookPendingDeletion = nil
        await viewModel.deletePendingBook()

        #expect(await repository.deletedBookIDs.isEmpty)
    }
}
