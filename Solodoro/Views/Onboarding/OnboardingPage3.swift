import SwiftUI

struct OnboardingPage3: View {
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            Image(systemName: "hand.thumbsup")
                .font(.system(size: 60))
                .foregroundStyle(Color.solodoroAccent)

            VStack(spacing: Spacing.md) {
                Text(String(localized: "onboarding_page3_title"))
                    .font(.title.weight(.medium))
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text(String(localized: "onboarding_page3_body"))
                    .font(.body)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.xl)

            Spacer()

            SolodoroButton(title: String(localized: "onboarding_start")) {
                onComplete()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.bottom, Spacing.xxl)
        }
    }
}
