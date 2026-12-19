import Database
import Foundation

extension BookEntity {
    func toDomain() -> BookData {
        BookData(
            id: id,
            title: title,
            author: author,
            genre: genre?.toDomain(),
            status: ReadingStatus(storedValue: status),
            rating: rating,
            startedDate: startedDate,
            finishedDate: finishedDate,
            summary: summary,
            note: note,
            coverPath: coverPath,
            isFavorite: isFavorite,
            totalPages: totalPages,
            currentPage: currentPage
        )
    }

    func apply(_ book: BookData, coverPath: String?, genre: BookGenreEntity?) {
        title = book.title
        author = book.author
        self.genre = genre
        status = book.status.rawValue
        rating = book.rating
        startedDate = book.startedDate
        finishedDate = book.finishedDate
        summary = book.summary
        note = book.note
        self.coverPath = coverPath
        isFavorite = book.isFavorite
        totalPages = book.totalPages
        currentPage = book.currentPage
    }
}

extension BookGenreEntity {
    func toDomain() -> BookGenre {
        BookGenre(id: id, name: name, isCustom: isCustom)
    }
}
