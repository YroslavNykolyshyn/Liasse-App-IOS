import SwiftUI
import UICore

public struct LibraryView: View {
    public init() {}

    public var body: some View {
        Text("Library")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    LibraryView()
}
