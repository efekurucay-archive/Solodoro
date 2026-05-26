import WidgetKit
import SwiftUI
import SwiftData

struct SolodoroWidgetEntry: TimelineEntry {
    let date: Date
    let focusMinutesToday: Int
    let sessionCountToday: Int
    let suggestedDuration: Int
}

struct SolodoroWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> SolodoroWidgetEntry {
        SolodoroWidgetEntry(date: .now, focusMinutesToday: 120, sessionCountToday: 4, suggestedDuration: 25)
    }

    func getSnapshot(in context: Context, completion: @escaping (SolodoroWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SolodoroWidgetEntry>) -> Void) {
        let entry = SolodoroWidgetEntry(
            date: .now,
            focusMinutesToday: 0,
            sessionCountToday: 0,
            suggestedDuration: 25
        )
        let timeline = Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(15 * 60)))
        completion(timeline)
    }
}

struct SolodoroWidgetSmallView: View {
    let entry: SolodoroWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(localized: "insights_today"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("\(entry.focusMinutesToday)")
                .font(.system(size: 36, weight: .light, design: .monospaced))
                .foregroundStyle(Color("Accent"))

            Text("dk")
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            Text("\(entry.sessionCountToday) seans")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .containerBackground(Color("BackgroundPrimary"), for: .widget)
    }
}

struct SolodoroWidgetMediumView: View {
    let entry: SolodoroWidgetEntry

    var body: some View {
        HStack {
            SolodoroWidgetSmallView(entry: entry)

            Divider()

            VStack(spacing: 8) {
                Text("\(entry.suggestedDuration) dk")
                    .font(.system(size: 24, weight: .light, design: .monospaced))
                    .foregroundStyle(Color("Accent"))

                Text("öneriliyor")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Link(destination: URL(string: "solodoro://start")!) {
                    Text(String(localized: "home_start_button"))
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color("Accent"))
                        .foregroundStyle(Color("BackgroundPrimary"))
                        .clipShape(Capsule())
                }
            }
            .frame(maxWidth: .infinity)
        }
        .containerBackground(Color("BackgroundPrimary"), for: .widget)
    }
}

struct SolodoroWidget: Widget {
    let kind = "SolodoroWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SolodoroWidgetProvider()) { entry in
            if #available(iOS 17.0, *) {
                switch WidgetFamily.systemSmall {
                default:
                    SolodoroWidgetSmallView(entry: entry)
                }
            }
        }
        .configurationDisplayName("Solodoro")
        .description("Bugünkü odak süren")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
