import SwiftUI
import UICore
import UIHome
import UILibrary
import UIPreferences
import UIStats

struct RootView: View {
    @State private var navigator = AppNavigator()

    var body: some View {
        NavigationStack(path: $navigator.path) {
            tabContent
                .background(AppColors.background)
        }
        .safeAreaInset(edge: .bottom) {
            if navigator.isOnTabRoot {
                BottomBarNavigation(selectedTab: navigator.selectedTab) { tab in
                    navigator.switchTab(to: tab)
                }
            }
        }
        .environment(navigator)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch navigator.selectedTab {
        case .home:
            HomeView()
        case .library:
            LibraryView()
        case .stats:
            StatsView()
        case .preferences:
            PreferencesView()
        }
    }
}

#Preview {
    RootView()
}
