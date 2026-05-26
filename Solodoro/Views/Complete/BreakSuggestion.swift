import SwiftUI

struct BreakSuggestion: View {
    let sessionsToday: Int

    private var isLongBreak: Bool {
        sessionsToday % 4 == 0
    }

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: isLongBreak ? "cup.and.saucer" : "leaf")
                .foregroundStyle(Color.solodoroAccent)

            Text(String(localized: isLongBreak ? "complete_break_long" : "complete_break_short"))
                .font(.callout)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(Spacing.md)
        .background(Color.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
