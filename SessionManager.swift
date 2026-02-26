import SwiftUI
import Combine

class SessionManager: ObservableObject {
    @Published var sessions: [SessionRecord] = []
    @Published var todayWorkMinutes: Int = 0

    private let sessionsKey = "pause_sessions"
    private var workTimer: Timer?

    init() {
        loadSessions()
        startWorkTimer()
    }

    // MARK: - Session Logging
    func logSession(type: ActivityType, duration: Int) {
        let record = SessionRecord(type: type, duration: duration)
        sessions.insert(record, at: 0)
        saveSessions()
    }

    // MARK: - Work Timer
    func startWorkTimer() {
        workTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.todayWorkMinutes += 1
        }
    }

    // MARK: - Persistence
    private func saveSessions() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: sessionsKey)
        }
    }

    private func loadSessions() {
        guard let data = UserDefaults.standard.data(forKey: sessionsKey),
              let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data) else { return }
        sessions = decoded
    }

    // MARK: - Stats
    var totalSessionCount: Int { sessions.count }

    var todaySessions: [SessionRecord] {
        let calendar = Calendar.current
        return sessions.filter { calendar.isDateInToday($0.date) }
    }

    var weeklyBreakMinutes: Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return sessions
            .filter { $0.date > weekAgo }
            .reduce(0) { $0 + $1.duration } / 60
    }
}
