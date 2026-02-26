import SwiftUI

struct SessionCompleteView: View {
    let activityType: ActivityType
    let duration: Int
    let onResume: () -> Void

    @State private var checkmarkScale: CGFloat = 0
    @State private var checkmarkOpacity: Double = 0
    @State private var contentOpacity: Double = 0
    @State private var pulse = false

    var body: some View {
        ZStack {
            PauseColors.backgroundDark.ignoresSafeArea()

            // Ambient particle drift (subtle gradient shift)
            RadialGradient(
                colors: [activityType.accentColor.opacity(0.08), Color.clear],
                center: .center,
                startRadius: 50,
                endRadius: 350
            )
            .ignoresSafeArea()
            .scaleEffect(pulse ? 1.15 : 1.0)
            .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: pulse)

            VStack(spacing: 0) {
                Spacer()

                // Checkmark
                ZStack {
                    // Outer pulse rings
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(activityType.accentColor.opacity(0.08 - Double(i) * 0.02), lineWidth: 1)
                            .frame(width: 140 + CGFloat(i * 40), height: 140 + CGFloat(i * 40))
                            .scaleEffect(pulse ? 1.1 : 1.0)
                            .animation(
                                .easeInOut(duration: 2).repeatForever(autoreverses: true)
                                    .delay(Double(i) * 0.3),
                                value: pulse
                            )
                    }

                    // Glow circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [activityType.accentColor.opacity(0.25), Color.clear],
                                center: .center, startRadius: 10, endRadius: 70
                            )
                        )
                        .frame(width: 120, height: 120)

                    // Checkmark circle
                    Circle()
                        .fill(activityType.accentColor.opacity(0.15))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle()
                                .strokeBorder(activityType.accentColor.opacity(0.5), lineWidth: 1.5)
                        )

                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(activityType.accentColor)
                }
                .scaleEffect(checkmarkScale)
                .opacity(checkmarkOpacity)

                Spacer().frame(height: 48)

                // Title & reflection
                VStack(spacing: 14) {
                    Text("You're back.")
                        .font(PauseFont.display(36))
                        .foregroundColor(PauseColors.textPrimary)

                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: activityType.icon)
                                .font(.system(size: 13))
                            Text(activityType.rawValue)
                                .font(PauseFont.body(14))
                        }
                        .foregroundColor(activityType.accentColor)

                        Text("\(duration / 60)m \(duration % 60 == 0 ? "" : "\(duration % 60)s") · Well done")
                            .font(PauseFont.caption(13))
                            .foregroundColor(PauseColors.textSecondary)
                    }
                }
                .opacity(contentOpacity)

                Spacer().frame(height: 60)

                // Reflection quote
                Text(reflectionQuote)
                    .font(PauseFont.body(15))
                    .foregroundColor(PauseColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 20)
                    .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(PauseColors.divider, lineWidth: 1)
                    )
                    .padding(.horizontal, 32)
                    .opacity(contentOpacity)

                Spacer()

                // Resume button
                Button(action: onResume) {
                    Text("Resume your session")
                        .font(PauseFont.heading(17))
                        .foregroundColor(PauseColors.backgroundDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(activityType.accentColor, in: RoundedRectangle(cornerRadius: 18))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
                .opacity(contentOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                checkmarkScale = 1
                checkmarkOpacity = 1
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
                contentOpacity = 1
            }
            pulse = true
        }
    }

    var reflectionQuote: String {
        switch activityType {
        case .breathing:
            return "\"Breath is the bridge which connects life to consciousness.\"\n— Thich Nhat Hanh"
        case .eyeRelief:
            return "\"Rest when you're weary. Refresh and renew yourself, your body, your mind.\"\n— Ralph Marston"
        case .grounding:
            return "\"The present moment is the only moment available to us.\"\n— Thich Nhat Hanh"
        }
    }
}
