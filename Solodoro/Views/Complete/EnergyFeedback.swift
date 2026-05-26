import SwiftUI

struct EnergyFeedback: View {
    let onSelect: (EnergyLevel) -> Void

    var body: some View {
        HStack(spacing: Spacing.lg) {
            ForEach(EnergyLevel.allCases, id: \.rawValue) { level in
                Button {
                    onSelect(level)
                } label: {
                    VStack(spacing: Spacing.xs) {
                        Image(systemName: level.symbolName)
                            .font(.title)
                            .foregroundStyle(Color.solodoroAccent)
                            .frame(width: 56, height: 56)
                            .background(Color.backgroundSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 14))

                        Text(String(localized: "\(level.localizationKey)"))
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "\(level.localizationKey)"))
            }
        }
    }
}
