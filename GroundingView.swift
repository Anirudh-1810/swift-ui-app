import SwiftUI

struct GroundingView: View {
    let onComplete: () -> Void
    let onDismiss: () -> Void

    private let senses = GroundingSense.all
    @State private var currentIndex = 0
    @State private var inputText = ""
    @State private var completedInputs: [String] = []
    @State private var cardOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1

    var currentSense: GroundingSense { senses[currentIndex] }
    var isLast: Bool { currentIndex == senses.count - 1 }

    var body: some View {
        ZStack {
            PauseGradients.groundingBg.ignoresSafeArea()

            VStack(spacing: 0) {

                // Nav
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(PauseColors.textSecondary)
                            .frame(width: 40, height: 40)
                            .background(PauseColors.backgroundCard.opacity(0.8), in: Circle())
                    }
                    Spacer()
                    Text("Grounding")
                        .font(PauseFont.heading(16))
                        .foregroundColor(PauseColors.textPrimary)
                    Spacer()
                    Color.clear.frame(width: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<senses.count, id: \.self) { i in
                        Circle()
                            .fill(i < currentIndex
                                  ? PauseColors.warmPeach
                                  : (i == currentIndex ? PauseColors.textPrimary : PauseColors.divider))
                            .frame(width: i == currentIndex ? 10 : 7, height: i == currentIndex ? 10 : 7)
                            .animation(.spring(response: 0.4), value: currentIndex)
                    }
                }
                .padding(.top, 16)

                // Completed cards stack (peek)
                ZStack {
                    ForEach(Array(senses.enumerated()), id: \.1.id) { index, sense in
                        if index < currentIndex {
                            CompletedSenseCard(sense: sense, input: completedInputs[index])
                                .scaleEffect(1 - CGFloat(currentIndex - index) * 0.04)
                                .offset(y: CGFloat(currentIndex - index) * -8)
                                .opacity(currentIndex - index == 1 ? 0.5 : 0)
                        }
                    }
                }
                .frame(height: currentIndex > 0 ? 40 : 0)
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .animation(.spring(response: 0.5), value: currentIndex)

                Spacer()

                // Active card
                VStack(spacing: 20) {
                    // Sense icon
                    ZStack {
                        Circle()
                            .fill(currentSense.color.opacity(0.15))
                            .frame(width: 80, height: 80)
                        Image(systemName: currentSense.icon)
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(currentSense.color)
                    }

                    // Number & sense name
                    VStack(spacing: 6) {
                        Text("\(currentSense.number)")
                            .font(PauseFont.display(48))
                            .foregroundColor(currentSense.color)
                        Text(currentSense.sense)
                            .font(PauseFont.heading(20))
                            .foregroundColor(PauseColors.textPrimary)
                    }

                    Text(currentSense.prompt)
                        .font(PauseFont.body(16))
                        .foregroundColor(PauseColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 8)

                    // Text input
                    ZStack(alignment: .topLeading) {
                        if inputText.isEmpty {
                            Text("Type what you notice…")
                                .font(PauseFont.body(15))
                                .foregroundColor(PauseColors.textTertiary)
                                .padding(.horizontal, 16)
                                .padding(.top, 14)
                        }
                        TextEditor(text: $inputText)
                            .font(PauseFont.body(15))
                            .foregroundColor(PauseColors.textPrimary)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .frame(height: 90)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .background(PauseColors.backgroundElevated, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(currentSense.color.opacity(0.3), lineWidth: 1)
                    )
                }
                .padding(28)
                .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 28))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .strokeBorder(currentSense.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 20)
                .offset(x: cardOffset)
                .opacity(cardOpacity)
                .id(currentIndex)

                Spacer()

                // CTA
                Button(action: advance) {
                    HStack(spacing: 10) {
                        Text(isLast ? "Complete" : "Next Sense")
                            .font(PauseFont.heading(16))
                        Image(systemName: isLast ? "checkmark" : "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(PauseColors.backgroundDark)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(currentSense.color, in: RoundedRectangle(cornerRadius: 18))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                .opacity(inputText.isEmpty ? 0.5 : 1)
                .disabled(inputText.isEmpty)
                .animation(.easeInOut(duration: 0.2), value: inputText.isEmpty)
            }
        }
    }

    func advance() {
        completedInputs.append(inputText)
        if isLast {
            onComplete()
            return
        }
        // Slide out
        withAnimation(.easeInOut(duration: 0.25)) {
            cardOffset = -40
            cardOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            inputText = ""
            currentIndex += 1
            cardOffset = 40
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                cardOffset = 0
                cardOpacity = 1
            }
        }
    }
}

struct CompletedSenseCard: View {
    let sense: GroundingSense
    let input: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: sense.icon)
                .font(.system(size: 14))
                .foregroundColor(sense.color)
            Text(input.prefix(40) + (input.count > 40 ? "…" : ""))
                .font(PauseFont.body(13))
                .foregroundColor(PauseColors.textSecondary)
                .lineLimit(1)
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(sense.color)
                .font(.system(size: 14))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 12))
    }
}
