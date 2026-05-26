import ActivityKit
import SwiftUI
import WidgetKit

struct SolodoroLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SolodoroAttributes.self) { context in
            // Lock Screen / StandBy view
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                        .frame(width: 50, height: 50)

                    Circle()
                        .trim(from: 0, to: progress(context.state))
                        .stroke(Color("Accent"), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 50, height: 50)
                        .rotationEffect(.degrees(-90))
                }

                VStack(alignment: .leading) {
                    Text("Solodoro")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(formatTime(context.state.remainingSeconds))
                        .font(.system(.title2, design: .monospaced, weight: .light))
                        .monospacedDigit()
                }

                Spacer()

                if context.state.isPaused {
                    Image(systemName: "pause.fill")
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .activityBackgroundTint(.black.opacity(0.8))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("Solodoro")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(formatTime(context.state.remainingSeconds))
                        .font(.system(.title3, design: .monospaced, weight: .light))
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: progress(context.state))
                        .tint(Color("Accent"))
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(Color("Accent"))
            } compactTrailing: {
                Text(formatTime(context.state.remainingSeconds))
                    .font(.system(.caption, design: .monospaced))
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(Color("Accent"))
            }
        }
    }

    private func progress(_ state: SolodoroAttributes.ContentState) -> Double {
        guard state.totalSeconds > 0 else { return 0 }
        return 1.0 - (Double(state.remainingSeconds) / Double(state.totalSeconds))
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
