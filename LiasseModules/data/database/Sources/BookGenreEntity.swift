import Foundation
import SwiftData

@Model
public final class BookGenreEntity {
    @Attribute(.unique) public var id: String
    public var name: String
    public var isCustom: Bool
    public var updatedAt: Date
    public var deletedAt: Date?
    public var isDirty: Bool

    @Relationship(deleteRule: .nullify, inverse: \BookEntity.genre)
    public var books: [BookEntity] = []

    public init(
        id: String,
        name: String,
        isCustom: Bool,
        updatedAt: Date,
        deletedAt: Date? = nil,
        isDirty: Bool = true
    ) {
        self.id = id
        self.name = name
        self.isCustom = isCustom
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
        self.isDirty = isDirty
    }

    public func markChanged(at date: Date) {
        updatedAt = date
        isDirty = true
    }
}
