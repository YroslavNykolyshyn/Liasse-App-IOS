import SwiftUI
import UICore

struct BottomBarNavigation: View {
    let selectedTab: AppTab
    let onTabSelected: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 4) {
            ForEach(BottomBarItem.allCases) { item in
                BottomBarButton(
                    item: item,
                    isSelected: item.tab == selectedTab,
                    action: { onTabSelected(item.tab) }
                )
            }
        }
        .padding(8)
        .background(AppColors.bottomBarBackground, in: Capsule())
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        .padding(.bottom, 8)
        .animation(.snappy, value: selectedTab)
    }
}

private struct BottomBarButton: View {
    let item: BottomBarItem
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 20))

                if isSelected {
                    Text(item.label)
                        .lineLimit(1)
                        .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .leading)))
                }
            }
            .frame(height: 48)
            .padding(.horizontal, 12)
            .foregroundStyle(isSelected ? AppColors.primary : AppColors.secondary)
            .background {
                if isSelected {
                    Capsule()
                        .fill(AppColors.surfaceVariant)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(item.label))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var selectedTab = AppTab.library

    BottomBarNavigation(selectedTab: selectedTab) { tab in
        selectedTab = tab
    }
}
