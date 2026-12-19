import Foundation
import ImageIO
import Model
import Testing
import UniformTypeIdentifiers

@Suite
struct BookCoverStorageTests {
    private let storage = BookCoverStorage(directory: TestData.temporaryDirectory())

    @Test func savesImageAsJPEG() throws {
        let path = try storage.save(try TestData.pngData())

        let data = try #require(try storage.read(path))
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        #expect(CGImageSourceGetType(source) as String? == UTType.jpeg.identifier)
        #expect(path.hasSuffix(".jpg"))
    }

    @Test func rejectsInvalidImageData() {
        #expect(throws: BookCoverStorageError.invalidImage) {
            try storage.save(Data("not an image".utf8))
        }
    }

    @Test func deletesSavedImage() throws {
        let path = try storage.save(try TestData.pngData())

        try storage.delete(path)

        #expect(try storage.read(path) == nil)
    }

    @Test func deletingMissingFileDoesNothing() throws {
        try storage.delete("missing.jpg")
    }

    @Test(arguments: ["", ".", "..", "../outside.jpg", "nested/cover.jpg", "/tmp/cover.jpg"])
    func rejectsPathsOutsideCoversFolder(path: String) {
        #expect(throws: BookCoverStorageError.invalidPath) {
            try storage.delete(path)
        }
    }
}
