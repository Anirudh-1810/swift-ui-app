import SwiftUI

struct EyeReliefView: View {
    let onComplete: () -> Void
    let onDismiss: () -> Void

    private let exercises: [(String, String, Double)] = [
        ("Look Far Away",    "Focus on something 20 feet away for 20 seconds. This reduces eye strain.",      20),
        ("Slow Eye Roll",    "Gently roll your eyes in a full circle. Repeat 3 times each direction.",        30),
        ("Palming",          "Cup warm hands over closed eyes. Feel the darkness and warmth soothe them.",    25),
        ("Blink Rapidly",    "Blink quickly 10–15 times to re-moisturize your eyes naturally.",               15),
    ]

    @State private var currentStep = 0
    @State private var timeLeft: Double = 0
    @State private var isBlinking = false
    @State private var eyeOpen = true
    @State private var timer: Timer? = nil
    @State private var blinkTimer: Timer? = nil

    var progress: Double {
        guard currentStep < exercises.count else { return 1 }
        let total = exercises[currentStep].2
        return 1 - (timeLeft / total)
    }

    var body: some View {
        ZStack {
            PauseGradients.eyeBg.ignoresSafeArea()

            VStack(spacing: 0) {

                // Nav
                HStack {
                    Button(action: { stopTimers(); onDismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(PauseColors.textSecondary)
                            .frame(width: 40, height: 40)
                            .background(PauseColors.backgroundCard.opacity(0.8), in: Circle())
                    }
                    Spacer()
                    Text("Eye Relief")
                        .font(PauseFont.heading(16))
                        .foregroundColor(PauseColors.textPrimary)
                    Spacer()
                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // Step progress dots
                HStack(spacing: 8) {
                    ForEach(0..<exercises.count, id: \.self) { i in
                        Capsule()
                            .fill(i <= currentStep ? PauseColors.softTeal : PauseColors.divider)
                            .frame(width: i == currentStep ? 24 : 8, height: 6)
                            .animation(.spring(response: 0.4), value: currentStep)
                    }
                }
                .padding(.top, 16)

                Spacer()

                // Animated eye
                AnimatedEyeView(isOpen: eyeOpen, accentColor: PauseColors.softTeal)
                    .frame(width: 160, height: 80)

                Spacer()

                // Exercise info card
                if currentStep < exercises.count {
                    let exercise = exercises[currentStep]
                    VStack(spacing: 16) {
                        Text(exercise.0)
                            .font(PauseFont.display(22))
                            .foregroundColor(PauseColors.textPrimary)
                            .multilineTextAlignment(.center)
                            .id(currentStep)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))

                        Text(exercise.1)
                            .font(PauseFont.body(15))
                            .foregroundColor(PauseColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 8)

                        // Timer arc
                        ZStack {
                            Circle()
                                .stroke(PauseColors.divider, lineWidth: 6)
                                .frame(width: 64, height: 64)
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(PauseColors.softTeal,
                                        style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                .frame(width: 64, height: 64)
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 0.5), value: progress)

                            Text("\(Int(timeLeft))")
                                .font(PauseFont.mono(18))
                                .foregroundColor(PauseColors.textPrimary)
                        }
                    }
                    .padding(28)
                    .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(PauseColors.softTeal.opacity(0.2), lineWidth: 1)
                    )
                    .padding(.horizontal, 24)
                    .animation(.easeInOut(duration: 0.35), value: currentStep)
                }

                Spacer()
                    .frame(height: 60)
            }
        }
        .onAppear { startStep(0) }
        .onDisappear { stopTimers() }
    }

    func startStep(_ step: Int) {
        guard step < exercises.count else {
            stopTimers()
            onComplete()
            return
        }
        currentStep = step
        timeLeft = exercises[step].2
        startBlinkAnimation(step: step)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            timeLeft -= 1
            if timeLeft <= 0 {
                timer?.invalidate()
                blinkTimer?.invalidate()
                withAnimation { startStep(step + 1) }
            }
        }
    }

    func startBlinkAnimation(step: Int) {
        // Different animation patterns per exercise
        let interval: Double = step == 3 ? 0.15 : 2.5
        blinkTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.15)) { eyeOpen = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.15)) { eyeOpen = true }
            }
        }
    }

    func stopTimers() {
        timer?.invalidate()
        blinkTimer?.invalidate()
        timer = nil
        blinkTimer = nil
    }
}

struct AnimatedEyeView: View {
    let isOpen: Bool
    let accentColor: Color

    var body: some View {
        ZStack {
            // Glow
            Ellipse()
                .fill(accentColor.opacity(0.1))
                .frame(width: 180, height: 90)

            // Eye white
            Ellipse()
                .fill(Color.white.opacity(0.08))
                .frame(width: 130, height: isOpen ? 65 : 4)
                .overlay(
                    // Iris
                    Circle()
                        .fill(accentColor.opacity(0.7))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Circle()
                                .fill(Color.black.opacity(0.9))
                                .frame(width: 22, height: 22)
                        )
                        .overlay(
                            Circle()
                                .fill(.white)
                                .frame(width: 8, height: 8)
                                .offset(x: 6, y: -6)
                        )
                        .opacity(isOpen ? 1 : 0)
                )
                .overlay(
                    // Eyelid lines
                    ZStack {
                        Ellipse()
                            .stroke(accentColor.opacity(0.6), lineWidth: 2)
                    }
                )
                .animation(.easeInOut(duration: 0.2), value: isOpen)
        }
    }
}
