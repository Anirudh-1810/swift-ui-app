import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var sessionManager: SessionManager

    private var groupedSessions: [(String, [SessionRecord])] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        var groups: [String: [SessionRecord]] = [:]
        for session in sessionManager.sessions {
            let key: String
            if calendar.isDateInToday(session.date) {
                key = "Today"
            } else if calendar.isDateInYesterday(session.date) {
                key = "Yesterday"
            } else {
                key = formatter.string(from: session.date)
            }
            groups[key, default: []].append(session)
        }

        let order = ["Today", "Yesterday"]
        var result: [(String, [SessionRecord])] = []
        for key in order where groups[key] != nil {
            result.append((key, groups[key]!))
        }
        for (key, values) in groups where !order.contains(key) {
            result.append((key, values))
        }
        return result
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                Text("Break History")
                    .font(PauseFont.display(28))
                    .foregroundColor(PauseColors.textPrimary)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                // Stats row
                HStack(spacing: 12) {
                    StatPill(value: "\(sessionManager.totalSessionCount)", label: "Total Breaks", color: PauseColors.sageGreen)
                    StatPill(value: "\(sessionManager.weeklyBreakMinutes)m", label: "This Week", color: PauseColors.warmPeach)
                    StatPill(value: "\(sessionManager.todaySessions.count)", label: "Today", color: PauseColors.softTeal)
                }
                .padding(.horizontal, 24)

                // Sessions list
                if sessionManager.sessions.isEmpty {
                    EmptyHistoryView()
                        .padding(.top, 60)
                } else {
                    VStack(spacing: 20) {
                        ForEach(groupedSessions, id: \.0) { group in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(group.0)
                                    .font(PauseFont.caption(13))
                                    .foregroundColor(PauseColors.textTertiary)
                                    .padding(.horizontal, 24)

                                VStack(spacing: 1) {
                                    ForEach(group.1) { session in
                                        HistoryRow(session: session)
                                    }
                                }
                                .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                }

                Spacer(minLength: 20)
            }
        }
        .background(PauseColors.backgroundDark)
    }
}

struct StatPill: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(PauseFont.display(22))
                .foregroundColor(color)
            Text(label)
                .font(PauseFont.caption(11))
                .foregroundColor(PauseColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct HistoryRow: View {
    let session: SessionRecord

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: session.type.icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(session.type.accentColor)
                .frame(width: 36, height: 36)
                .background(session.type.accentColor.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(session.type.rawValue)
                    .font(PauseFont.body(15))
                    .foregroundColor(PauseColors.textPrimary)
                Text(session.date, style: .time)
                    .font(PauseFont.caption(12))
                    .foregroundColor(PauseColors.textTertiary)
            }

            Spacer()

            Text(session.durationFormatted)
                .font(PauseFont.mono(13))
                .foregroundColor(PauseColors.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 48))
                .foregroundColor(PauseColors.textTertiary)
            Text("No breaks yet")
                .font(PauseFont.heading(18))
                .foregroundColor(PauseColors.textPrimary)
            Text("Complete a breathing, eye relief, or grounding session to see it here.")
                .font(PauseFont.body(14))
                .foregroundColor(PauseColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
    }
}
