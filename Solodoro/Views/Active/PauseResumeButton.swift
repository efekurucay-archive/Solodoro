import SwiftUI

struct PauseResumeButton: View {
    let isPaused: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                .font(.title)
                .foregroundStyle(Color.solodoroAccent)
                .frame(width: 64, height: 64)
                .background(Color.backgroundSecondary)
                .clipShape(Circle())
        }
    }
}
