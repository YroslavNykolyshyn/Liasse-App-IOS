public protocol AppLifecycleObserving: Sendable {
    var isForegroundUpdates: AsyncStream<Bool> { get }
}
