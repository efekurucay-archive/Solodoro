import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]
    @State private var timerService = TimerService()
    @State private var showActiveSession = false
    @State private var showCustomDuration = false
    @State private var selectedDuration: Int = 25

    private var recommendation: Recommendation {
        let ctx = FocusContext.current(allSessions: sessions)
        let engine = AdaptiveEngine(sessions: sessions, context: ctx)
        return engine.recommendDuration()
    }

    private var todaySessionCount: Int {
        sessions.filter { Calendar.current.isDateInToday($0.startedAt) }.count
    }

    private var todayFocusMinutes: Int {
        sessions
            .filter { Calendar.current.isDateInToday($0.startedAt) }
            .reduce(0) { $0 + $1.actualDuration }
    }

    private var todaySummary: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        formatter.zeroFormattingBehavior = .dropAll
        let timeString = formatter.string(from: TimeInterval(todayFocusMinutes * 60)) ?? "0m"
        return String(localized: "home_today_summary \(timeString) \(todaySessionCount)")
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: Spacing.lg) {
                    RecommendationCard(recommendation: recommendation)

                    Text(recommendation.explanation)
                        .font(.subheadline)
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.lg)
                }

                Spacer()

                VStack(spacing: Spacing.md) {
                    QuickStartButton {
                        startSession()
                    }
                    .padding(.horizontal, Spacing.lg)

                    Button {
                        showCustomDuration = true
                    } label: {
                        Text(String(localized: "home_custom_duration"))
                            .font(.subheadline)
                            .foregroundStyle(Color.solodoroAccent)
                    }
                }

                Spacer()
                    .frame(height: Spacing.xl)

                VStack(spacing: Spacing.xs) {
                    Text(String(localized: "insights_today"))
                        .font(.caption)
                        .foregroundStyle(Color.textTertiary)
                    Text(todaySummary)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(.bottom, Spacing.lg)
            }
            .frame(maxWidth: .infinity)
            .background(Color.backgroundPrimary)
            .navigationTitle("Solodoro")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: Spacing.md) {
                        NavigationLink {
                            InsightsView()
                        } label: {
                            Image(systemName: "chart.bar")
                                .foregroundStyle(Color.textSecondary)
                        }

                        NavigationLink {
                            SettingsView()
                        } label: {
                            Image(systemName: "gearshape")
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $showActiveSession) {
                ActiveSessionView(timerService: timerService)
            }
            .sheet(isPresented: $showCustomDuration) {
                CustomDurationSheet(duration: $selectedDuration) {
                    showCustomDuration = false
                    startSession(duration: selectedDuration)
                }
                .presentationDetents([.medium])
                .presentationCornerRadius(24)
            }
        }
    }

    private func startSession(duration: Int? = nil) {
        let dur = duration ?? recommendation.duration
        selectedDuration = dur
        HapticsService.light()

        let ctx = FocusContext.current(allSessions: sessions)
        let session = FocusSession(plannedDuration: dur, context: ctx)
        modelContext.insert(session)

        timerService.start(durationMinutes: dur)
        showActiveSession = true
    }
}

struct CustomDurationSheet: View {
    @Binding var duration: Int
    let onStart: () -> Void

    private let durations = Array(stride(from: 5, through: 90, by: 5))

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text(String(localized: "home_custom_duration"))
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.textPrimary)
                .padding(.top, Spacing.sm)

            Picker("", selection: $duration) {
                ForEach(durations, id: \.self) { min in
                    Text("\(min) dk")
                        .tag(min)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 180)

            SolodoroButton(title: String(localized: "home_start_button")) {
                onStart()
            }
            .padding(.horizontal, Spacing.lg)
        }
        .padding(.vertical, Spacing.lg)
        .background(Color.backgroundSecondary)
    }
}
