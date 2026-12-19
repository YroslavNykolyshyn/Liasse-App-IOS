public struct BookGenre: Hashable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let isCustom: Bool

    public init(id: String, name: String, isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.isCustom = isCustom
    }
}

public enum BookGenres {
    public static let fiction = "fiction"
    public static let fantasy = "fantasy"
    public static let scienceFiction = "science_fiction"
    public static let mystery = "mystery"
    public static let thriller = "thriller"
    public static let romance = "romance"
    public static let horror = "horror"
    public static let history = "history"
    public static let biography = "biography"
    public static let selfHelp = "self"

    public static let predefined: [BookGenre] = [
        BookGenre(id: fiction, name: "Fiction"),
        BookGenre(id: fantasy, name: "Fantasy"),
        BookGenre(id: scienceFiction, name: "Science Fiction"),
        BookGenre(id: mystery, name: "Mystery"),
        BookGenre(id: thriller, name: "Thriller"),
        BookGenre(id: romance, name: "Romance"),
        BookGenre(id: horror, name: "Horror"),
        BookGenre(id: history, name: "History"),
        BookGenre(id: biography, name: "Biography"),
        BookGenre(id: selfHelp, name: "Self Help")
    ]

    public static func sorted(_ genres: [BookGenre]) -> [BookGenre] {
        let order = Dictionary(uniqueKeysWithValues: predefined.enumerated().map { ($1.id, $0) })
        let predefinedGenres = genres
            .filter { !$0.isCustom }
            .sorted { order[$0.id, default: .max] < order[$1.id, default: .max] }
        let customGenres = genres
            .filter(\.isCustom)
            .sorted { $0.name.lowercased() < $1.name.lowercased() }
        return predefinedGenres + customGenres
    }
}
