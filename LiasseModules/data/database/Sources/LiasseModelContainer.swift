import SwiftData

public enum LiasseModelContainer {
    public static var schema: Schema {
        Schema([
            BookEntity.self,
            BookGenreEntity.self
        ])
    }

    public static func make(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Self.schema
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: configuration)
    }
}
