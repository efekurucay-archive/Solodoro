import SwiftUI

struct InsightCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        SolodoroCard {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.textTertiary)
                Text(value)
                    .font(.title2.weight(.medium))
                    .foregroundStyle(Color.solodoroAccent)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }
}
