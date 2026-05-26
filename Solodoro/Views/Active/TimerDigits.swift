import SwiftUI

struct TimerDigits: View {
    let timeString: String

    var body: some View {
        Text(timeString)
            .font(.system(size: 72, weight: .light, design: .monospaced))
            .foregroundStyle(Color.textPrimary)
            .monospacedDigit()
            .accessibilityLabel(timeString)
    }
}
