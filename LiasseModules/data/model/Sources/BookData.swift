import Foundation

public struct BookData: Hashable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var author: String
    public var genre: BookGenre?
    public var status: ReadingStatus
    public var rating: Double?
    public var startedDate: Date?
    public var finishedDate: Date?
    public var summary: String?
    public var note: String?
    public var coverPath: String?
    public var isFavorite: Bool
    public var totalPages: Int?
    public var currentPage: Int?

    public init(
        id: String = UUID().uuidString,
        title: String,
        author: String,
        genre: BookGenre? = nil,
        status: ReadingStatus = .alreadyRead,
        rating: Double? = nil,
        startedDate: Date? = nil,
        finishedDate: Date? = nil,
        summary: String? = nil,
        note: String? = nil,
        coverPath: String? = nil,
        isFavorite: Bool = false,
        totalPages: Int? = nil,
        currentPage: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.genre = genre
        self.status = status
        self.rating = rating
        self.startedDate = startedDate
        self.finishedDate = finishedDate
        self.summary = summary
        self.note = note
        self.coverPath = coverPath
        self.isFavorite = isFavorite
        self.totalPages = totalPages
        self.currentPage = currentPage
    }
}
