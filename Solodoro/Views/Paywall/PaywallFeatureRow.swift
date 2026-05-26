import SwiftUI

struct PaywallFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.solodoroAccent)
                .frame(width: 24)

            Text(text)
                .font(.body)
                .foregroundStyle(Color.textPrimary)
        }
    }
}
