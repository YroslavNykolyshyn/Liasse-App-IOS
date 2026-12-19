import CoreGraphics
import Foundation
import ImageIO
import Model
import SharedApp
import Testing
import UniformTypeIdentifiers

struct SilentLogger: AppLogger {
    func debug(_ message: String, tag: String) {}
    func info(_ message: String, tag: String) {}
    func warning(_ message: String, tag: String, error: (any Error)?) {}
    func error(_ message: String, tag: String, error: (any Error)?) {}
}

enum TestData {
    static let date = Date(timeIntervalSince1970: 1_800_000_000)

    static func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }

    static func pngData(width: Int = 8, height: Int = 8) throws -> Data {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(red: 0.45, green: 0.32, blue: 0.24, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try #require(context.makeImage())

        let output = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(
            output,
            UTType.png.identifier as CFString,
            1,
            nil
        ))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
        return output as Data
    }

    static func book(
        id: String = UUID().uuidString,
        title: String = "Dune",
        status: ReadingStatus = .alreadyRead,
        genre: BookGenre? = nil
    ) -> BookData {
        BookData(
            id: id,
            title: title,
            author: "Frank Herbert",
            genre: genre,
            status: status,
            rating: 4.5,
            startedDate: date,
            finishedDate: date,
            summary: "Spice",
            note: "Reread",
            totalPages: 412,
            currentPage: 12
        )
    }
}
