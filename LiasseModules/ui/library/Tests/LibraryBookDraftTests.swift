import Foundation
import Model
import Testing
@testable import UILibrary

@Suite
struct LibraryBookDraftTests {
    private let book = BookData(
        id: "dune",
        title: "Dune",
        author: "Frank Herbert",
        genre: BookGenre(id: BookGenres.scienceFiction, name: "Science Fiction"),
        rating: 4,
        startedDate: Date(timeIntervalSince1970: 1_700_000_000),
        finishedDate: Date(timeIntervalSince1970: 1_800_000_000),
        summary: "Spice",
        note: "Reread",
        coverPath: "cover.jpg",
        isFavorite: true,
        totalPages: 412,
        currentPage: 412
    )

    @Test func roundTripsBook() {
        let draft = LibraryBookDraft(book: book)

        #expect(draft.applied(to: book) == book)
    }

    @Test func applyingKeepsFieldsTheFormDoesNotEdit() {
        var draft = LibraryBookDraft(book: book)
        draft.title = "Dune Messiah"

        let updated = draft.applied(to: book)

        #expect(updated.id == book.id)
        #expect(updated.coverPath == book.coverPath)
        #expect(updated.isFavorite)
        #expect(updated.status == book.status)
        #expect(updated.currentPage == book.currentPage)
        #expect(updated.title == "Dune Messiah")
    }

    @Test func emptyTextBecomesNil() {
        var draft = LibraryBookDraft(book: book)
        draft.summary = "   "
        draft.note = ""

        let updated = draft.applied(to: book)

        #expect(updated.summary == nil)
        #expect(updated.note == nil)
    }

    @Test func bookWithoutOptionalFieldsGivesEmptyDraft() {
        let draft = LibraryBookDraft(book: BookData(title: "Emma", author: "Jane Austen"))

        #expect(draft.rating == 0)
        #expect(draft.totalPages.isEmpty)
        #expect(draft.summary.isEmpty)
        #expect(draft.note.isEmpty)
    }
}
