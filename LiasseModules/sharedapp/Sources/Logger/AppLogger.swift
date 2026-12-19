public protocol AppLogger: Sendable {
    func debug(_ message: String, tag: String)
    func info(_ message: String, tag: String)
    func warning(_ message: String, tag: String, error: (any Error)?)
    func error(_ message: String, tag: String, error: (any Error)?)
}

public extension AppLogger {
    func warning(_ message: String, tag: String) {
        warning(message, tag: tag, error: nil)
    }

    func error(_ message: String, tag: String) {
        error(message, tag: tag, error: nil)
    }
}
