import SwiftUI
import UICore

enum BottomBarItem: CaseIterable, Identifiable {
    case home
    case library
    case stats
    case preferences

    var id: AppTab {
        tab
    }

    var tab: AppTab {
        switch self {
        case .home: .home
        case .library: .library
        case .stats: .stats
        case .preferences: .preferences
        }
    }

    var label: LocalizedStringKey {
        switch self {
        case .home: "Home"
        case .library: "Library"
        case .stats: "Stats"
        case .preferences: "Preferences"
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .library: "books.vertical"
        case .stats: "chart.bar"
        case .preferences: "gearshape"
        }
    }
}
