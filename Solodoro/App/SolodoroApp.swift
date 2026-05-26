import SwiftUI
import SwiftData

@main
struct SolodoroApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: FocusSession.self)
    }
}
