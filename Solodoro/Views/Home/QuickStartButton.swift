import SwiftUI

struct QuickStartButton: View {
    let action: () -> Void

    var body: some View {
        SolodoroButton(
            title: String(localized: "home_start_button"),
            action: action
        )
    }
}
