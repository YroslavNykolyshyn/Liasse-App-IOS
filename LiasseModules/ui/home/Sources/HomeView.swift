import SwiftUI
import UICore

public struct HomeView: View {
    public init() {}

    public var body: some View {
        Text("Home")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    HomeView()
}
