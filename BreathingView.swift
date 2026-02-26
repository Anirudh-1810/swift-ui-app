import SwiftUI

struct BreathingView: View {
    let onComplete: () -> Void
    let onDismiss: () -> Void

    @State private var phase: BreathPhase = .inhale
    @State private var circleScale: CGFloat = 0.6
    @State private var phaseTimeLeft: Double = 4
    @State private var totalProgress: Double = 0
    @State private var isRunning = false
    @State private var cycleCount = 0
    private let totalCycles = 4
    private let totalDuration: Double = 120 // 2 min

    // Timer
    @State private var timer: Timer? = nil
    @State private var elapsed: Double = 0

    var progressFraction: Double {
        min(elapsed / totalDuration, 1.0)
    }

    var glowColor: Color {
        switch phase {
        case .inhale: return PauseColors.sageGreen
        case .hold:   return PauseColors.softTeal
        case .exhale: return PauseColors.warmPeach
        }
    }

    var body: some View {
        ZStack {
            PauseGradients.breathingBg.ignoresSafeArea()

            VStack(spacing: 0) {

                // Nav
                HStack {
                    Button(action: { stopTimer(); onDismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(PauseColors.textSecondary)
                            .frame(width: 40, height: 40)
                            .background(PauseColors.backgroundCard.opacity(0.8), in: Circle())
                    }
                    Spacer()
                    Text("Breathing")
                        .font(PauseFont.heading(16))
                        .foregroundColor(PauseColors.textPrimary)
                    Spacer()
                    // Haptic indicator
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .font(.system(size: 16))
                        .foregroundColor(PauseColors.textTertiary)
                        .frame(width: 40, height: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                Spacer()

                // Main breathing circle
                ZStack {
                    // Outer glow rings
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(glowColor.opacity(0.06 - Double(i) * 0.015), lineWidth: 1)
                            .frame(width: 200 + CGFloat(i * 50),
                                   height: 200 + CGFloat(i * 50))
                            .scaleEffect(circleScale * (1 + CGFloat(i) * 0.08))
                    }

                    // Progress arc
                    Circle()
                        .trim(from: 0, to: progressFraction)
                        .stroke(
                            glowColor.opacity(0.4),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 220, height: 220)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.5), value: progressFraction)

                    // Core circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [glowColor.opacity(0.35), glowColor.opacity(0.05)],
                                center: .center,
                                startRadius: 10,
                                endRadius: 100
                            )
                        )
                        .frame(width: 180, height: 180)
                        .scaleEffect(circleScale)
                        .overlay(
                            Circle()
                                .strokeBorder(glowColor.opacity(0.5), lineWidth: 1.5)
                                .scaleEffect(circleScale)
                        )

                    // Phase info
                    VStack(spacing: 6) {
                        Text(phase.rawValue)
                            .font(PauseFont.display(22))
                            .foregroundColor(.white)
                        Text("\(Int(phaseTimeLeft))s")
                            .font(PauseFont.mono(16))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .scaleEffect(circleScale)
                }
                .animation(.easeInOut(duration: phase.duration), value: circleScale)

                Spacer()

                // Instruction
                VStack(spacing: 8) {
                    Text(phase.instruction)
                        .font(PauseFont.body(18))
                        .foregroundColor(PauseColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .id(phase)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .animation(.easeInOut(duration: 0.4), value: phase)

                    Text("Cycle \(min(cycleCount + 1, totalCycles)) of \(totalCycles)")
                        .font(PauseFont.caption(13))
                        .foregroundColor(PauseColors.textTertiary)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .onAppear { startExercise() }
        .onDisappear { stopTimer() }
    }

    func startExercise() {
        isRunning = true
        transitionToPhase(.inhale)
        startGlobalTimer()
    }

    func transitionToPhase(_ newPhase: BreathPhase) {
        phase = newPhase
        phaseTimeLeft = newPhase.duration

        withAnimation(.easeInOut(duration: newPhase.duration)) {
            circleScale = newPhase == .inhale ? 1.0 : (newPhase == .hold ? 1.0 : 0.6)
        }

        // Phase countdown
        var countdown = newPhase.duration
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            guard isRunning else { t.invalidate(); return }
            countdown -= 1
            phaseTimeLeft = countdown
            if countdown <= 0 {
                t.invalidate()
                let next = newPhase.next
                if next == .inhale { cycleCount += 1 }
                if cycleCount >= totalCycles {
                    stopTimer()
                    onComplete()
                } else {
                    transitionToPhase(next)
                }
            }
        }
    }

    func startGlobalTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            guard isRunning else { return }
            elapsed += 0.5
            if elapsed >= totalDuration {
                stopTimer()
                onComplete()
            }
        }
    }

    func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
