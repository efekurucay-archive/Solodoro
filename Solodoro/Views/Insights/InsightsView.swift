import SwiftUI
import SwiftData

struct InsightsView: View {
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]

    private var todaySessions: [FocusSession] {
        sessions.filter { Calendar.current.isDateInToday($0.startedAt) }
    }

    private var completedSessions: [FocusSession] {
        sessions.filter { $0.endedAt != nil }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                todaySummarySection
                hourlyPerformanceSection
                durationPerformanceSection
                weeklyTrendSection
                historySection
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .background(Color.backgroundPrimary)
        .navigationTitle(String(localized: "insights_title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    AlgorithmExplanationView()
                } label: {
                    Image(systemName: "questionmark.circle")
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    // MARK: - Today Summary

    @ViewBuilder
    private var todaySummarySection: some View {
        let totalMinutes = todaySessions.reduce(0) { $0 + $1.actualDuration }
        let sessionCount = todaySessions.count
        let avgReward = todaySessions.isEmpty ? 0.0
            : todaySessions.map(\.reward).reduce(0, +) / Double(sessionCount)

        SolodoroCard {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(String(localized: "insights_today"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                HStack(spacing: Spacing.xl) {
                    statItem(value: "\(totalMinutes)", label: String(localized: "insights_minutes_short"))
                    statItem(value: "\(sessionCount)", label: String(localized: "insights_sessions_short"))
                    statItem(value: "\(Int(avgReward * 100))%", label: String(localized: "insights_efficiency"))
                }
            }
        }
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: Spacing.xs) {
            Text(value)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color.solodoroAccent)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.textTertiary)
        }
    }

    // MARK: - Hourly Performance

    @ViewBuilder
    private var hourlyPerformanceSection: some View {
        let buckets = (0...3).map { bucket -> (String, Double) in
            let bucketSessions = completedSessions.filter { $0.contextHourBucket == bucket }
            let avg = bucketSessions.isEmpty ? 0.0
                : bucketSessions.map(\.reward).reduce(0, +) / Double(bucketSessions.count)
            let label = switch bucket {
            case 0: String(localized: "bucket_morning")
            case 1: String(localized: "bucket_midday")
            case 2: String(localized: "bucket_afternoon")
            default: String(localized: "bucket_evening")
            }
            return (label, avg)
        }
        let maxAvg = buckets.map(\.1).max() ?? 1.0

        SolodoroCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text(String(localized: "insights_hourly_performance"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                ForEach(Array(buckets.enumerated()), id: \.offset) { _, item in
                    HStack(spacing: Spacing.sm) {
                        Text(item.0)
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 80, alignment: .leading)

                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(item.1 == maxAvg ? Color.solodoroAccent : Color.textTertiary.opacity(0.3))
                                .frame(width: maxAvg > 0 ? geo.size.width * (item.1 / maxAvg) : 0)
                        }
                        .frame(height: 20)

                        Text("\(Int(item.1 * 100))%")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                            .frame(width: 36, alignment: .trailing)
                    }
                }
            }
        }
    }

    // MARK: - Duration Performance

    @ViewBuilder
    private var durationPerformanceSection: some View {
        let arms = [15, 20, 25, 30, 35, 40, 45]
        let armData = arms.compactMap { arm -> (Int, Double, Int)? in
            let armSessions = completedSessions.filter { $0.plannedDuration == arm }
            guard !armSessions.isEmpty else { return nil }
            let avg = armSessions.map(\.reward).reduce(0, +) / Double(armSessions.count)
            return (arm, avg, armSessions.count)
        }

        if !armData.isEmpty {
            SolodoroCard {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text(String(localized: "insights_duration_performance"))
                        .font(.headline)
                        .foregroundStyle(Color.textPrimary)

                    ForEach(armData, id: \.0) { arm, avg, count in
                        HStack {
                            Text("\(arm) dk")
                                .font(.caption)
                                .foregroundStyle(Color.textSecondary)
                                .frame(width: 50, alignment: .leading)

                            ProgressView(value: avg)
                                .tint(Color.solodoroAccent)

                            Text("\(Int(avg * 100))%")
                                .font(.caption)
                                .foregroundStyle(Color.textSecondary)
                                .frame(width: 36, alignment: .trailing)

                            Text("(\(count))")
                                .font(.caption2)
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Weekly Trend

    @ViewBuilder
    private var weeklyTrendSection: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let days = (0..<7).reversed().map { offset -> (String, Int) in
            let date = calendar.date(byAdding: .day, value: -offset, to: today)!
            let daySessions = completedSessions.filter {
                calendar.isDate($0.startedAt, inSameDayAs: date)
            }
            let minutes = daySessions.reduce(0) { $0 + $1.actualDuration }
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            return (formatter.string(from: date), minutes)
        }
        let maxMinutes = max(days.map(\.1).max() ?? 1, 1)

        SolodoroCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text(String(localized: "insights_weekly_trend"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                HStack(alignment: .bottom, spacing: Spacing.sm) {
                    ForEach(Array(days.enumerated()), id: \.offset) { _, item in
                        VStack(spacing: Spacing.xs) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.solodoroAccent.opacity(item.1 > 0 ? 1 : 0.2))
                                .frame(height: CGFloat(item.1) / CGFloat(maxMinutes) * 80)

                            Text(item.0)
                                .font(.caption2)
                                .foregroundStyle(Color.textTertiary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 100)
            }
        }
    }

    // MARK: - History

    @ViewBuilder
    private var historySection: some View {
        let recentSessions = Array(completedSessions.prefix(50))

        if !recentSessions.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(String(localized: "insights_history"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                ForEach(recentSessions, id: \.id) { session in
                    HistoryRow(session: session)
                }
            }
        }
    }
}

struct HistoryRow: View {
    let session: FocusSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(Color.textPrimary)

                Text("\(session.actualDuration) dk")
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            HStack(spacing: Spacing.xs) {
                Text(session.completed ? "completed" : "cancelled")
                    .font(.caption2)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, 2)
                    .background(session.completed ? Color.solodoroAccent.opacity(0.15) : Color.solodoroWarning.opacity(0.15))
                    .foregroundStyle(session.completed ? Color.solodoroAccent : Color.solodoroWarning)
                    .clipShape(Capsule())

                rewardStars
            }
        }
        .padding(.vertical, Spacing.xs)
    }

    @ViewBuilder
    private var rewardStars: some View {
        let reward = session.reward
        let stars = reward > 0.8 ? 3 : reward > 0.5 ? 2 : 1
        HStack(spacing: 1) {
            ForEach(0..<stars, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundStyle(Color.solodoroAccent)
            }
        }
    }
}
