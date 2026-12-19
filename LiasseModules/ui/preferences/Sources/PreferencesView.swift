import SwiftUI
import UICore

public struct PreferencesView: View {
    public init() {}

    public var body: some View {
        Text("Preferences")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PreferencesView()
}
