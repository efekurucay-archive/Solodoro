import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss

    private var features: [(icon: String, text: String)] {
        [
            ("infinity", String(localized: "paywall_feature_unlimited")),
            ("slider.horizontal.3", String(localized: "paywall_feature_custom")),
            ("chart.bar", String(localized: "paywall_feature_insights")),
            ("icloud", String(localized: "paywall_feature_icloud")),
            ("platter.filled.top.and.arrow.up.iphone", String(localized: "paywall_feature_live_activity")),
            ("sparkles", String(localized: "paywall_feature_future")),
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    Image(systemName: "timer")
                        .font(.system(size: 48))
                        .foregroundStyle(Color.solodoroAccent)
                        .padding(.top, Spacing.xl)

                    VStack(spacing: Spacing.sm) {
                        Text(String(localized: "paywall_title"))
                            .font(.title.weight(.medium))
                            .foregroundStyle(Color.textPrimary)

                        Text(String(localized: "paywall_subtitle"))
                            .font(.subheadline)
                            .foregroundStyle(Color.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: Spacing.md) {
                        ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                            PaywallFeatureRow(
                                icon: feature.icon,
                                text: feature.text
                            )
                        }
                    }
                    .padding(.horizontal, Spacing.lg)

                    VStack(spacing: Spacing.sm) {
                        SolodoroButton(title: String(localized: "paywall_purchase_button")) {
                            // StoreService purchase — FAZ 12
                        }
                        .padding(.horizontal, Spacing.lg)

                        Text(String(localized: "paywall_no_subscription"))
                            .font(.caption)
                            .foregroundStyle(Color.textTertiary)
                    }

                    Button(String(localized: "paywall_restore")) {
                        // restore — FAZ 12
                    }
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.bottom, Spacing.lg)
                }
            }
            .background(Color.backgroundPrimary)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(Color.textSecondary)
                    }
                }
            }
        }
    }
}
