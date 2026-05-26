import SwiftUI

struct EndSessionSheet: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text(String(localized: "active_end_confirm_title"))
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.textPrimary)

            Text(String(localized: "active_end_confirm_message"))
                .font(.body)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: Spacing.sm) {
                SolodoroButton(title: String(localized: "active_end_early")) {
                    onConfirm()
                }

                SolodoroButton(title: String(localized: "active_resume"), style: .text) {
                    onCancel()
                }
            }
        }
        .padding(Spacing.lg)
        .background(Color.backgroundSecondary)
    }
}
