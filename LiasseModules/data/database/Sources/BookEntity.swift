import Foundation
import SwiftData

@Model
public final class BookEntity {
    @Attribute(.unique) public var id: String
    public var title: String
    public var author: String
    public var genre: BookGenreEntity?
    public var status: String
    public var rating: Double?
    public var startedDate: Date?
    public var finishedDate: Date?
    public var summary: String?
    public var note: String?
    public var coverPath: String?
    public var coverObjectPath: String?
    public var isFavorite: Bool
    public var totalPages: Int?
    public var currentPage: Int?
    public var updatedAt: Date
    public var deletedAt: Date?
    public var isDirty: Bool

    public init(
        id: String,
        title: String,
        author: String,
        status: String,
        updatedAt: Date,
        isFavorite: Bool = false,
        isDirty: Bool = true
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.status = status
        self.updatedAt = updatedAt
        self.isFavorite = isFavorite
        self.isDirty = isDirty
    }

    public func markChanged(at date: Date) {
        updatedAt = date
        isDirty = true
    }
}
