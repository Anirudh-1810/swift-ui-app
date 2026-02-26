import SwiftUI

struct ContentView: View {
    @EnvironmentObject var sessionManager: SessionManager
    @State private var selectedTab: Tab = .home
    @State private var activeScreen: ActiveScreen? = nil

    var body: some View {
        ZStack {
            PauseColors.backgroundDark.ignoresSafeArea()

            Group {
                switch activeScreen {
                case .fatigueCheckin:
                    FatigueCheckinView(onSelect: { feeling in
                        activeScreen = nil
                    }, onSkip: {
                        activeScreen = nil
                    })
                    .transition(.move(edge: .bottom).combined(with: .opacity))

                case .breathing:
                    BreathingView(onComplete: {
                        sessionManager.logSession(type: .breathing, duration: 120)
                        activeScreen = .sessionComplete(.breathing, 120)
                    }, onDismiss: { activeScreen = nil })
                    .transition(.opacity)

                case .eyeRelief:
                    EyeReliefView(onComplete: {
                        sessionManager.logSession(type: .eyeRelief, duration: 90)
                        activeScreen = .sessionComplete(.eyeRelief, 90)
                    }, onDismiss: { activeScreen = nil })
                    .transition(.opacity)

                case .grounding:
                    GroundingView(onComplete: {
                        sessionManager.logSession(type: .grounding, duration: 150)
                        activeScreen = .sessionComplete(.grounding, 150)
                    }, onDismiss: { activeScreen = nil })
                    .transition(.opacity)

                case .sessionComplete(let type, let duration):
                    SessionCompleteView(activityType: type, duration: duration) {
                        activeScreen = nil
                    }
                    .transition(.opacity)

                default:
                    mainTabView
                }
            }
            .animation(.easeInOut(duration: 0.35), value: activeScreen)
        }
    }

    var mainTabView: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .home:
                    HomeView(onStartActivity: { type in
                        activeScreen = screenFor(type)
                    })
                case .history:
                    HistoryView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            PauseTabBar(selectedTab: $selectedTab)
        }
    }

    func screenFor(_ type: ActivityType) -> ActiveScreen {
        switch type {
        case .breathing: return .breathing
        case .eyeRelief: return .eyeRelief
        case .grounding: return .grounding
        }
    }
}

enum Tab: String, CaseIterable {
    case home, history, settings
}

enum ActiveScreen: Equatable {
    case fatigueCheckin
    case breathing
    case eyeRelief
    case grounding
    case sessionComplete(ActivityType, Int)

    static func == (lhs: ActiveScreen, rhs: ActiveScreen) -> Bool {
        switch (lhs, rhs) {
        case (.fatigueCheckin, .fatigueCheckin): return true
        case (.breathing, .breathing): return true
        case (.eyeRelief, .eyeRelief): return true
        case (.grounding, .grounding): return true
        case (.sessionComplete(let a, let b), .sessionComplete(let c, let d)): return a == c && b == d
        default: return false
        }
    }
}
