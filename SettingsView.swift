import SwiftUI

struct SettingsView: View {
    @AppStorage("hapticEnabled")    var hapticEnabled    = true
    @AppStorage("reminderEnabled")  var reminderEnabled  = false
    @AppStorage("reminderInterval") var reminderInterval = 60  // minutes
    @AppStorage("userName")         var userName         = ""

    private let intervals = [30, 45, 60, 90, 120]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                Text("Settings")
                    .font(PauseFont.display(28))
                    .foregroundColor(PauseColors.textPrimary)
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                // Profile
                SettingsSection(title: "Profile") {
                    SettingsRow(icon: "person.fill", label: "Your Name", iconColor: PauseColors.sageGreen) {
                        TextField("Enter your name", text: $userName)
                            .font(PauseFont.body(15))
                            .foregroundColor(PauseColors.textSecondary)
                            .multilineTextAlignment(.trailing)
                    }
                }

                // Preferences
                SettingsSection(title: "Preferences") {
                    SettingsRow(icon: "waveform.path.ecg", label: "Haptic Feedback", iconColor: PauseColors.softTeal) {
                        Toggle("", isOn: $hapticEnabled)
                            .toggleStyle(SwitchToggleStyle(tint: PauseColors.sageGreen))
                    }
                    Divider().background(PauseColors.divider).padding(.leading, 52)
                    SettingsRow(icon: "bell.fill", label: "Break Reminders", iconColor: PauseColors.warmPeach) {
                        Toggle("", isOn: $reminderEnabled)
                            .toggleStyle(SwitchToggleStyle(tint: PauseColors.sageGreen))
                    }
                    if reminderEnabled {
                        Divider().background(PauseColors.divider).padding(.leading, 52)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Remind me every")
                                .font(PauseFont.body(14))
                                .foregroundColor(PauseColors.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.top, 8)

                            HStack(spacing: 8) {
                                ForEach(intervals, id: \.self) { interval in
                                    Button {
                                        reminderInterval = interval
                                    } label: {
                                        Text(interval >= 60 ? "\(interval/60)h" : "\(interval)m")
                                            .font(PauseFont.caption(12))
                                            .foregroundColor(reminderInterval == interval
                                                             ? PauseColors.backgroundDark
                                                             : PauseColors.textSecondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(
                                                reminderInterval == interval
                                                ? PauseColors.sageGreen
                                                : PauseColors.backgroundElevated,
                                                in: Capsule()
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                        }
                    }
                }

                // About
                SettingsSection(title: "About") {
                    SettingsInfoRow(icon: "app.fill", label: "App", value: "Pause", iconColor: PauseColors.sageGreen)
                    Divider().background(PauseColors.divider).padding(.leading, 52)
                    SettingsInfoRow(icon: "tag.fill", label: "Version", value: "1.0.0", iconColor: PauseColors.warmPeach)
                    Divider().background(PauseColors.divider).padding(.leading, 52)
                    SettingsInfoRow(icon: "wifi.slash", label: "Mode", value: "Offline", iconColor: PauseColors.softTeal)
                }

                // App tagline
                Text("Pause · A mindful break companion.\nBuilt for the Swift Student Challenge.")
                    .font(PauseFont.caption(12))
                    .foregroundColor(PauseColors.textTertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                Spacer(minLength: 20)
            }
        }
        .background(PauseColors.backgroundDark)
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(PauseFont.caption(11))
                .foregroundColor(PauseColors.textTertiary)
                .tracking(1)
                .padding(.horizontal, 28)

            VStack(spacing: 0) {
                content
            }
            .background(PauseColors.backgroundCard, in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Settings Row (with custom control)
struct SettingsRow<Control: View>: View {
    let icon: String
    let label: String
    let iconColor: Color
    @ViewBuilder let control: Control

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: 28, height: 28)
                .background(iconColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 7))

            Text(label)
                .font(PauseFont.body(15))
                .foregroundColor(PauseColors.textPrimary)

            Spacer()
            control
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Settings Info Row
struct SettingsInfoRow: View {
    let icon: String
    let label: String
    let value: String
    let iconColor: Color

    var body: some View {
        SettingsRow(icon: icon, label: label, iconColor: iconColor) {
            Text(value)
                .font(PauseFont.body(14))
                .foregroundColor(PauseColors.textTertiary)
        }
    }
}
