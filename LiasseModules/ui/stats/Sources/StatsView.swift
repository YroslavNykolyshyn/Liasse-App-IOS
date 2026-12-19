import SwiftUI
import UICore

public struct StatsView: View {
    public init() {}

    public var body: some View {
        Text("Stats")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    StatsView()
}
