import SwiftUI

struct ExerciseCard: View {
    let type: ActivityType
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topLeading) {
                // Background
                RoundedRectangle(cornerRadius: 20)
                    .fill(PauseColors.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(type.gradient)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(type.accentColor.opacity(0.2), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 12) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(type.accentColor.opacity(0.15))
                            .frame(width: 48, height: 48)
                        Image(systemName: type.icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(type.accentColor)
                    }

                    Spacer()

                    // Labels
                    VStack(alignment: .leading, spacing: 4) {
                        Text(type.rawValue)
                            .font(PauseFont.heading(17))
                            .foregroundColor(PauseColors.textPrimary)

                        Text(type.description)
                            .font(PauseFont.caption(12))
                            .foregroundColor(PauseColors.textSecondary)
                            .lineLimit(2)
                    }

                    // Duration badge
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10, weight: .medium))
                        Text(type.duration)
                            .font(PauseFont.caption(11))
                    }
                    .foregroundColor(type.accentColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(type.accentColor.opacity(0.12), in: Capsule())
                }
                .padding(18)
            }
        }
        .buttonStyle(CardButtonStyle())
    }
}

struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
