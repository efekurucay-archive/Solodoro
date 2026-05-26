import SwiftUI
import SwiftData

struct ActiveSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]
    @Bindable var timerService: TimerService
    @State private var showEndSheet = false
    @State private var showComplete = false

    private var currentSession: FocusSession? {
        sessions.first
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button {
                    if timerService.state == .running {
                        timerService.pause()
                    } else if timerService.state == .paused {
                        timerService.resume()
                    }
                } label: {
                    Image(systemName: timerService.state == .paused ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(Spacing.lg)
            }

            Spacer()

            ZStack {
                TimerRingView(progress: timerService.progress, lineWidth: 6)
                    .frame(width: 260, height: 260)

                TimerDigits(timeString: timerService.formattedRemaining)
            }

            Text(String(localized: "active_of_total \(timerService.totalSeconds / 60)"))
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .padding(.top, Spacing.md)

            Spacer()

            Button {
                showEndSheet = true
            } label: {
                Text(String(localized: "active_end_early"))
                    .font(.subheadline)
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(.bottom, Spacing.xxl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backgroundPrimary)
        .confirmationDialog(
            String(localized: "active_end_confirm_title"),
            isPresented: $showEndSheet,
            titleVisibility: .visible
        ) {
            Button(String(localized: "active_end_early"), role: .destructive) {
                endSessionEarly()
            }
        } message: {
            Text(String(localized: "active_end_confirm_message"))
        }
        .onChange(of: timerService.state) { _, newState in
            if newState == .completed {
                completeSession()
            }
        }
        .fullScreenCover(isPresented: $showComplete) {
            if let session = currentSession {
                SessionCompleteView(session: session) {
                    showComplete = false
                    dismiss()
                }
            }
        }
    }

    private func endSessionEarly() {
        HapticsService.warning()
        timerService.stop()

        if let session = currentSession {
            session.completed = false
            session.actualDuration = timerService.elapsedSeconds / 60
            session.interruptions = timerService.interruptions
            session.endedAt = Date()
        }

        showComplete = true
    }

    private func completeSession() {
        if let session = currentSession {
            session.completed = true
            session.actualDuration = session.plannedDuration
            session.interruptions = timerService.interruptions
            session.endedAt = Date()
        }

        showComplete = true
    }
}
