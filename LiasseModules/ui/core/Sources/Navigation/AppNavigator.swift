import Observation
import SwiftUI

@MainActor
@Observable
public final class AppNavigator {
    public var selectedTab: AppTab
    public var path = NavigationPath()

    public var isOnTabRoot: Bool {
        path.isEmpty
    }

    public init(selectedTab: AppTab = .home) {
        self.selectedTab = selectedTab
    }

    public func switchTab(to tab: AppTab) {
        guard tab != selectedTab || !isOnTabRoot else {
            return
        }
        path = NavigationPath()
        selectedTab = tab
    }
}
