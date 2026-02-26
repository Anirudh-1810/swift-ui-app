import SwiftUI

// MARK: - Activity Type
enum ActivityType: String, Codable, CaseIterable, Equatable {
    case breathing  = "Breathing"
    case eyeRelief  = "Eye Relief"
    case grounding  = "Grounding"

    var icon: String {
        switch self {
        case .breathing: return "wind"
        case .eyeRelief: return "eye"
        case .grounding: return "leaf"
        }
    }

    var description: String {
        switch self {
        case .breathing: return "Calm your nervous system"
        case .eyeRelief: return "Rest and restore your vision"
        case .grounding: return "Reconnect with the present"
        }
    }

    var duration: String {
        switch self {
        case .breathing: return "2 min"
        case .eyeRelief: return "90 sec"
        case .grounding: return "2.5 min"
        }
    }

    var accentColor: Color {
        switch self {
        case .breathing: return PauseColors.sageGreen
        case .eyeRelief: return PauseColors.softTeal
        case .grounding: return PauseColors.warmPeach
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .breathing: return PauseGradients.cardGreenShimmer
        case .eyeRelief: return PauseGradients.cardTealShimmer
        case .grounding: return PauseGradients.cardPeachShimmer
        }
    }
}

// MARK: - Fatigue Level
enum FatigueLevel: Int, CaseIterable {
    case energized = 1, focused, neutral, tired, exhausted

    var emoji: String {
        switch self {
        case .energized:  return "⚡️"
        case .focused:    return "🎯"
        case .neutral:    return "😌"
        case .tired:      return "😴"
        case .exhausted:  return "🪫"
        }
    }

    var label: String {
        switch self {
        case .energized:  return "Energized"
        case .focused:    return "Focused"
        case .neutral:    return "Neutral"
        case .tired:      return "Tired"
        case .exhausted:  return "Exhausted"
        }
    }
}

// MARK: - Session Record
struct SessionRecord: Codable, Identifiable {
    let id: UUID
    let type: ActivityType
    let duration: Int      // seconds
    let date: Date

    init(type: ActivityType, duration: Int) {
        self.id = UUID()
        self.type = type
        self.duration = duration
        self.date = Date()
    }

    var durationFormatted: String {
        let min = duration / 60
        let sec = duration % 60
        if min == 0 { return "\(sec)s" }
        if sec == 0 { return "\(min)m" }
        return "\(min)m \(sec)s"
    }
}

// MARK: - Breathing Phase
enum BreathPhase: String {
    case inhale = "Inhale"
    case hold   = "Hold"
    case exhale = "Exhale"

    var duration: Double {
        switch self {
        case .inhale: return 4
        case .hold:   return 4
        case .exhale: return 6
        }
    }

    var instruction: String {
        switch self {
        case .inhale: return "Breathe in slowly…"
        case .hold:   return "Hold gently…"
        case .exhale: return "Let it all go…"
        }
    }

    var next: BreathPhase {
        switch self {
        case .inhale: return .hold
        case .hold:   return .exhale
        case .exhale: return .inhale
        }
    }
}

// MARK: - Grounding Sense
struct GroundingSense: Identifiable {
    let id = UUID()
    let number: Int
    let sense: String
    let icon: String
    let prompt: String
    let color: Color
}

extension GroundingSense {
    static let all: [GroundingSense] = [
        GroundingSense(number: 5, sense: "See",   icon: "eye.fill",      prompt: "Name 5 things you can see right now",   color: PauseColors.sageGreen),
        GroundingSense(number: 4, sense: "Touch", icon: "hand.raised.fill", prompt: "Notice 4 things you can physically feel", color: PauseColors.warmPeach),
        GroundingSense(number: 3, sense: "Hear",  icon: "ear.fill",      prompt: "Identify 3 sounds around you",          color: PauseColors.softTeal),
        GroundingSense(number: 2, sense: "Smell", icon: "nose.fill",     prompt: "Catch 2 scents in your environment",    color: Color(hex: "#B083E8")),
        GroundingSense(number: 1, sense: "Taste", icon: "mouth.fill",    prompt: "Notice 1 taste in your mouth",          color: Color(hex: "#E87C8A")),
    ]
}
