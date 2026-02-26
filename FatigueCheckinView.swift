import SwiftUI

struct FatigueCheckinView: View {
    let onSelect: (FatigueLevel) -> Void
    let onSkip: () -> Void

    @State private var selected: FatigueLevel? = nil
    @State private var appeared = false

    var body: some View {
        ZStack {
            // Blurred dark background
            Color.black.opacity(0.6).ignoresSafeArea()
                .background(.ultraThinMaterial)

            VStack(spacing: 32) {
                Spacer()

                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(PauseColors.textTertiary)
                    .frame(width: 40, height: 4)

                // Title
                VStack(spacing: 10) {
                    Text("How are you feeling")
                        .font(PauseFont.display(26))
                        .foregroundColor(PauseColors.textPrimary)
                    Text("right now?")
                        .font(PauseFont.display(26))
                        .foregroundColor(PauseColors.textPrimary)
                    Text("This helps us recommend the best activity for you.")
                        .font(PauseFont.body(14))
                        .foregroundColor(PauseColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }

                // Fatigue options
                VStack(spacing: 12) {
                    ForEach(FatigueLevel.allCases, id: \.rawValue) { level in
                        FatigueOption(level: level,
                                      isSelected: selected == level) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selected = level
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                onSelect(level)
                            }
                        }
                        .offset(y: appeared ? 0 : 40)
                        .opacity(appeared ? 1 : 0)
                        .animation(
                            .spring(response: 0.5, dampingFraction: 0.8)
                                .delay(Double(level.rawValue) * 0.07),
                            value: appeared
                        )
                    }
                }
                .padding(.horizontal, 24)

                // Skip
                Button(action: onSkip) {
                    Text("Skip for now")
                        .font(PauseFont.body(14))
                        .foregroundColor(PauseColors.textSecondary)
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .background(
                PauseColors.backgroundCard
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous)),
                alignment: .bottom
            )
            .padding(.top, 120)
        }
        .onAppear {
            withAnimation { appeared = true }
        }
    }
}

struct FatigueOption: View {
    let level: FatigueLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(level.emoji)
                    .font(.system(size: 28))

                Text(level.label)
                    .font(PauseFont.body(16))
                    .foregroundColor(PauseColors.textPrimary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(PauseColors.sageGreen)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected
                          ? PauseColors.sageGreen.opacity(0.15)
                          : PauseColors.backgroundElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                isSelected ? PauseColors.sageGreen.opacity(0.5) : PauseColors.divider,
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}
