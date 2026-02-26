import SwiftUI

// MARK: - Colors
enum PauseColors {
    static let backgroundDark     = Color(hex: "#0D1117")
    static let backgroundCard     = Color(hex: "#161B22")
    static let backgroundElevated = Color(hex: "#1C2128")

    static let sageGreen    = Color(hex: "#7FB069")
    static let sageLight    = Color(hex: "#A8C89B")
    static let warmPeach    = Color(hex: "#E8A87C")
    static let softTeal     = Color(hex: "#4ECDC4")

    static let textPrimary   = Color(hex: "#E6EDF3")
    static let textSecondary = Color(hex: "#8B949E")
    static let textTertiary  = Color(hex: "#484F58")

    static let divider       = Color(hex: "#21262D")
    static let glowGreen     = Color(hex: "#7FB069").opacity(0.3)
    static let glowPeach     = Color(hex: "#E8A87C").opacity(0.25)
    static let glowTeal      = Color(hex: "#4ECDC4").opacity(0.25)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
enum PauseFont {
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func heading(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func caption(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func mono(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}

// MARK: - Gradients
enum PauseGradients {
    static let breathingBg = LinearGradient(
        colors: [Color(hex: "#0D1117"), Color(hex: "#0D2B2A")],
        startPoint: .top, endPoint: .bottom
    )
    static let eyeBg = LinearGradient(
        colors: [Color(hex: "#080B0F"), Color(hex: "#0D1117")],
        startPoint: .top, endPoint: .bottom
    )
    static let groundingBg = LinearGradient(
        colors: [Color(hex: "#0D1117"), Color(hex: "#1A1208")],
        startPoint: .top, endPoint: .bottom
    )
    static let cardGreenShimmer = LinearGradient(
        colors: [Color(hex: "#7FB069").opacity(0.15), Color(hex: "#7FB069").opacity(0.05)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardPeachShimmer = LinearGradient(
        colors: [Color(hex: "#E8A87C").opacity(0.15), Color(hex: "#E8A87C").opacity(0.05)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardTealShimmer = LinearGradient(
        colors: [Color(hex: "#4ECDC4").opacity(0.15), Color(hex: "#4ECDC4").opacity(0.05)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}
