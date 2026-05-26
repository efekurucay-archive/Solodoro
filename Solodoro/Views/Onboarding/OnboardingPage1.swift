import SwiftUI

struct OnboardingPage1: View {
    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            Image(systemName: "timer")
                .font(.system(size: 60))
                .foregroundStyle(Color.solodoroAccent)

            VStack(spacing: Spacing.md) {
                Text(String(localized: "onboarding_page1_title"))
                    .font(.title.weight(.medium))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text(String(localized: "onboarding_page1_body"))
                    .font(.body)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.xl)

            Spacer()
            Spacer()
        }
    }
}
