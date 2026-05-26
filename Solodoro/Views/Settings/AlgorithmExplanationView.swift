import SwiftUI

struct AlgorithmExplanationView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text(String(localized: "algorithm_explanation_title"))
                    .font(.title2.weight(.medium))
                    .foregroundStyle(Color.textPrimary)

                Text(String(localized: "algorithm_explanation_body"))
                    .font(.body)
                    .foregroundStyle(Color.textSecondary)
                    .lineSpacing(4)

                phaseCard(
                    icon: "1.circle",
                    title: "Cold Start (0-9)",
                    description: String(localized: "home_phase_cold_start")
                )

                phaseCard(
                    icon: "2.circle",
                    title: "Exploration (10-49)",
                    description: String(localized: "home_phase_exploration \(25)")
                )

                phaseCard(
                    icon: "3.circle",
                    title: "Personalization (50+)",
                    description: String(localized: "home_phase_personalization_bucket \("Sabah") \(30) \(78)")
                )
            }
            .padding(Spacing.lg)
        }
        .background(Color.backgroundPrimary)
        .navigationTitle(String(localized: "insights_how_it_works"))
    }

    private func phaseCard(icon: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.solodoroAccent)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                Text(description)
                    .font(.callout)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(Spacing.md)
        .background(Color.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
