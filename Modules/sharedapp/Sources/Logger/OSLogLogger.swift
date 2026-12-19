import Foundation
import OSLog

public struct OSLogLogger: AppLogger {
    private let subsystem: String

    public init(subsystem: String = Bundle.main.bundleIdentifier ?? "com.liasse.mobile") {
        self.subsystem = subsystem
    }

    public func debug(_ message: String, tag: String) {
        logger(for: tag).debug("\(message, privacy: .public)")
    }

    public func info(_ message: String, tag: String) {
        logger(for: tag).info("\(message, privacy: .public)")
    }

    public func warning(_ message: String, tag: String, error: (any Error)?) {
        logger(for: tag).warning("\(format(message, error: error), privacy: .public)")
    }

    public func error(_ message: String, tag: String, error: (any Error)?) {
        logger(for: tag).error("\(format(message, error: error), privacy: .public)")
    }

    private func logger(for tag: String) -> Logger {
        Logger(subsystem: subsystem, category: tag)
    }

    private func format(_ message: String, error: (any Error)?) -> String {
        guard let error else {
            return message
        }
        return "\(message): \(error)"
    }
}
