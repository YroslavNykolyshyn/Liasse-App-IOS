import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum BookCoverStorageError: Error, Equatable {
    case invalidImage
    case invalidPath
}

public struct BookCoverStorage: Sendable {
    private static let maxPixelSize = 1600
    private static let compressionQuality = 0.85

    private let directory: URL

    public init(directory: URL = BookCoverStorage.defaultDirectory) {
        self.directory = directory
    }

    public static var defaultDirectory: URL {
        URL.applicationSupportDirectory.appending(path: "covers", directoryHint: .isDirectory)
    }

    public func save(_ imageData: Data) throws -> String {
        let jpegData = try Self.jpegData(from: imageData)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let fileName = "\(UUID().uuidString).jpg"
        try jpegData.write(to: directory.appending(path: fileName), options: .atomic)
        return fileName
    }

    public func url(for path: String) throws -> URL {
        let isPlainFileName = !path.isEmpty
            && path != "."
            && path != ".."
            && !path.contains("/")
        guard isPlainFileName else {
            throw BookCoverStorageError.invalidPath
        }
        return directory.appending(path: path)
    }

    public func read(_ path: String) throws -> Data? {
        let fileURL = try url(for: path)
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        return try Data(contentsOf: fileURL)
    }

    public func delete(_ path: String) throws {
        let fileURL = try url(for: path)
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return
        }
        try FileManager.default.removeItem(at: fileURL)
    }

    private static func jpegData(from imageData: Data) throws -> Data {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        guard
            let source = CGImageSourceCreateWithData(imageData as CFData, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else {
            throw BookCoverStorageError.invalidImage
        }

        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            output,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else {
            throw BookCoverStorageError.invalidImage
        }
        let properties: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: compressionQuality]
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw BookCoverStorageError.invalidImage
        }
        return output as Data
    }
}
