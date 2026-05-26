import SwiftUI

struct SolodoroButton: View {
    let title: String
    let action: () -> Void
    var style: Style = .primary

    enum Style {
        case primary, secondary, text
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.body.weight(.medium))
                .frame(maxWidth: style == .text ? nil : .infinity)
                .padding(.vertical, style == .text ? Spacing.sm : Spacing.md)
                .padding(.horizontal, Spacing.lg)
                .foregroundStyle(foregroundColor)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: .backgroundPrimary
        case .secondary: .solodoroAccent
        case .text: .solodoroAccent
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: .solodoroAccent
        case .secondary: .accentSecondary.opacity(0.2)
        case .text: .clear
        }
    }
}
