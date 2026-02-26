import SwiftUI

struct PauseTabBar: View {
    @Binding var selectedTab: Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach([Tab.home, .history, .settings], id: \.self) { tab in
                TabBarItem(tab: tab, isSelected: selectedTab == tab) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(
            PauseColors.backgroundCard
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(PauseColors.divider),
                    alignment: .top
                )
        )
    }
}

struct TabBarItem: View {
    let tab: Tab
    let isSelected: Bool
    let action: () -> Void

    var icon: String {
        switch tab {
        case .home:     return isSelected ? "house.fill"     : "house"
        case .history:  return isSelected ? "clock.fill"     : "clock"
        case .settings: return isSelected ? "gearshape.fill" : "gearshape"
        }
    }

    var label: String {
        switch tab {
        case .home:     return "Home"
        case .history:  return "History"
        case .settings: return "Settings"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(isSelected ? PauseColors.sageGreen : PauseColors.textTertiary)
                Text(label)
                    .font(PauseFont.caption(10))
                    .foregroundColor(isSelected ? PauseColors.sageGreen : PauseColors.textTertiary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
