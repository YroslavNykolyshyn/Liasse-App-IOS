public protocol NetworkMonitoring: Sendable {
    var isOnlineUpdates: AsyncStream<Bool> { get }
    func isOnline() async -> Bool
}
