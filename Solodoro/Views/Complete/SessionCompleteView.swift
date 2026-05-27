import SwiftUI

struct SessionCompleteView: View {
    let session: FocusSession
    let onDismiss: () -> Void
    @State private var showCheckmark = false
    @State private var autoDismissTask: Task<Void, Never>?

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.solodoroAccent)
                .scaleEffect(showCheckmark ? 1.0 : 0.5)
                .opacity(showCheckmark ? 1.0 : 0.0)

            VStack(spacing: Spacing.sm) {
                Text(String(localized: "complete_title"))
                    .font(.title2.weight(.medium))
                    .foregroundStyle(Color.textPrimary)

                Text(String(localized: "complete_subtitle \(session.actualDuration) \(session.plannedDuration)"))
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            VStack(spacing: Spacing.md) {
                Text(String(localized: "complete_question"))
                    .font(.body)
                    .foregroundStyle(Color.textPrimary)

                EnergyFeedback { level in
                    session.energyReport = level.rawValue
                    HapticsService.light()
                    onDismiss()
                }
            }

            Button {
                onDismiss()
            } label: {
                Text(String(localized: "complete_skip"))
                    .font(.subheadline)
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(.top, Spacing.sm)

            breakSuggestionView

            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backgroundPrimary)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.3)) {
                showCheckmark = true
            }
            autoDismissTask = Task {
                try? await Task.sleep(for: .seconds(30))
                if !Task.isCancelled {
                    await MainActor.run { onDismiss() }
                }
            }
        }
        .onDisappear {
            autoDismissTask?.cancel()
        }
    }

    @ViewBuilder
    private var breakSuggestionView: some View {
        let isLongBreak = session.contextSessionsToday % 4 == 0
        if isLongBreak {
            Text(String(localized: "complete_break_long"))
                .font(.caption)
                .foregroundStyle(Color.textTertiary)
                .padding(.top, Spacing.sm)
        } else {
            Text(String(localized: "complete_break_short"))
                .font(.caption)
                .foregroundStyle(Color.textTertiary)
                .padding(.top, Spacing.sm)
        }
    }
}
