import SwiftUI

struct HomeView: View {
    @EnvironmentObject var sessionManager: SessionManager
    let onStartActivity: (ActivityType) -> Void

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Working late?"
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(greeting)
                        .font(PauseFont.caption(14))
                        .foregroundColor(PauseColors.textSecondary)
                    Text("Take it slow.")
                        .font(PauseFont.display(32))
                        .foregroundColor(PauseColors.textPrimary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // MARK: - Session Ring Card
                SessionRingCard(workMinutes: sessionManager.todayWorkMinutes,
                                sessionCount: sessionManager.todaySessions.count)
                    .padding(.horizontal, 24)

                // MARK: - Activities
                VStack(alignment: .leading, spacing: 14) {
                    Text("Break Activities")
                        .font(PauseFont.heading(16))
                        .foregroundColor(PauseColors.textSecondary)
                        .padding(.horizontal, 24)

                    // 2-column grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ExerciseCard(type: .breathing)  { onStartActivity(.breathing) }
                        ExerciseCard(type: .eyeRelief)  { onStartActivity(.eyeRelief) }
                    }
                    .padding(.horizontal, 24)

                    ExerciseCard(type: .grounding) { onStartActivity(.grounding) }
                        .padding(.horizontal, 24)
                        .frame(height: 120)
                }

                // MARK: - Recent Activity
                if !sessionManager.sessions.isEmpty {
                    RecentActivitySection(sessions: Array(sessionManager.sessions.prefix(3)))
                        .padding(.horizontal, 24)
                }

                Spacer(minLength: 20)
            }
        }
        .background(PauseColors.backgroundDark)
    }
}

// MARK: - Session Ring Card
struct SessionRingCard: View {
    let workMinutes: Int
    let sessionCount: Int

    @State private var ringProgress: Double = 0
    private let maxWorkMinutes: Double = 480 // 8 hours

    var body: some View {
        HStack(spacing: 20) {
            // Ring
            ZStack {
                Circle()
                    .stroke(PauseColors.divider, lineWidth: 8)
                    .frame(width: 80, height: 80)
                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(
                        AngularGradient(colors: [PauseColors.sageGreen, PauseColors.sageLight],
                                        center: .center),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.2), value: ringProgress)

                VStack(spacing: 0) {
                    Text("\(workMinutes)")
                        .font(PauseFont.display(18))
                        .foregroundColor(PauseColors.textPrimary)
                    Text("min")
                        .font(PauseFont.caption(10))
                        .foregroundColor(PauseColors.textSecondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Today's Focus")
                    .font(PauseFont.heading(16))
                    .foregroundColor(PauseColors.textPrimary)
                Text("You've been working for \(workMinutes) minutes today.")
                    .font(PauseFont.body(13))
                    .foregroundColor(PauseColors.textSecondary)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 11))
                    Text("\(sessionCount) break\(sessionCount == 1 ? "" : "s") taken")
                        .font(PauseFont.caption(12))
                }
                .foregroundColor(PauseColors.sageGreen)
            }

            Spacer()
        }
        .padding(20)
        .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(PauseColors.divider, lineWidth: 1)
        )
        .onAppear {
            ringProgress = min(Double(workMinutes) / maxWorkMinutes, 1.0)
        }
    }
}

// MARK: - Recent Activity
struct RecentActivitySection: View {
    let sessions: [SessionRecord]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Breaks")
                .font(PauseFont.heading(16))
                .foregroundColor(PauseColors.textSecondary)

            VStack(spacing: 8) {
                ForEach(sessions) { session in
                    HStack {
                        Image(systemName: session.type.icon)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(session.type.accentColor)
                            .frame(width: 32, height: 32)
                            .background(session.type.accentColor.opacity(0.12), in: Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.type.rawValue)
                                .font(PauseFont.body(14))
                                .foregroundColor(PauseColors.textPrimary)
                            Text(session.date, style: .relative)
                                .font(PauseFont.caption(12))
                                .foregroundColor(PauseColors.textSecondary)
                        }

                        Spacer()

                        Text(session.durationFormatted)
                            .font(PauseFont.mono(12))
                            .foregroundColor(PauseColors.textTertiary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
