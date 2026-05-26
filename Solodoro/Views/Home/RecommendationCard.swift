import SwiftUI

struct RecommendationCard: View {
    let recommendation: Recommendation

    var body: some View {
        SolodoroCard {
            VStack(spacing: Spacing.sm) {
                Text("\(recommendation.duration)")
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundStyle(Color.solodoroAccent)

                Text(String(localized: "home_recommendation_minutes \(recommendation.duration)"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
