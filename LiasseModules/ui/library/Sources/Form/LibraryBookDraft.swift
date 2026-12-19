import Foundation
import Model

struct LibraryBookDraft: Equatable {
    var title = ""
    var author = ""
    var genre: BookGenre?
    var rating = 0
    var startedDate: Date?
    var finishedDate: Date?
    var totalPages = ""
    var summary = ""
    var note = ""

    init() {}

    init(book: BookData) {
        title = book.title
        author = book.author
        genre = book.genre
        rating = Int((book.rating ?? 0).rounded())
        startedDate = book.startedDate
        finishedDate = book.finishedDate
        totalPages = book.totalPages.map(String.init) ?? ""
        summary = book.summary ?? ""
        note = book.note ?? ""
    }

    var validationErrors: Set<BookValidationError> {
        BookValidator.validate(title: title, author: author, totalPages: totalPages)
    }

    func revalidated(
        _ errors: Set<BookValidationError>,
        comparedTo previous: LibraryBookDraft
    ) -> Set<BookValidationError> {
        var updated = errors
        if title != previous.title {
            updated = BookValidator.revalidate(.title, value: title, in: updated)
        }
        if author != previous.author {
            updated = BookValidator.revalidate(.author, value: author, in: updated)
        }
        if totalPages != previous.totalPages {
            updated = BookValidator.revalidate(.totalPages, value: totalPages, in: updated)
        }
        return updated
    }

    func applied(to book: BookData) -> BookData {
        var updated = book
        updated.title = title.trimmed
        updated.author = author.trimmed
        updated.genre = genre
        updated.rating = rating > 0 ? Double(rating) : nil
        updated.startedDate = startedDate
        updated.finishedDate = finishedDate
        updated.totalPages = Int(totalPages)
        updated.summary = summary.trimmed.nilIfEmpty
        updated.note = note.trimmed.nilIfEmpty
        return updated
    }
}

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
