import SwiftUI
import UICore
import UIHome
import UILibrary
import UIPreferences
import UIStats

struct RootView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            tab(.home, title: "Home", systemImage: "house") {
                HomeView()
            }
            tab(.library, title: "Library", systemImage: "books.vertical") {
                LibraryView()
            }
            tab(.stats, title: "Stats", systemImage: "chart.bar") {
                StatsView()
            }
            tab(.preferences, title: "Preferences", systemImage: "gearshape") {
                PreferencesView()
            }
        }
        .tint(AppColors.primary)
    }

    private func tab<Content: View>(
        _ appTab: AppTab,
        title: LocalizedStringKey,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationStack {
            content()
                .background(AppColors.background)
        }
        .tabItem {
            Label(title, systemImage: systemImage)
        }
        .tag(appTab)
    }
}

#Preview {
    RootView()
}
