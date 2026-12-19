public enum ReadingStatus: String, CaseIterable, Sendable {
    case toRead = "to_read"
    case reading = "reading"
    case alreadyRead = "already_read"
    case unknown = "none"

    public init(storedValue: String) {
        self = ReadingStatus(rawValue: storedValue) ?? .unknown
    }
}
