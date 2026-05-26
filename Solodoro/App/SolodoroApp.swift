import SwiftUI
import SwiftData

@main
struct SolodoroApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @AppStorage("appTheme") private var appTheme = "system"
    @State private var storeService = StoreService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(colorScheme)
                .environment(storeService)
                .task {
                    await storeService.checkEntitlement()
                    await storeService.loadProducts()
                }
                .task {
                    await storeService.listenForTransactions()
                }
        }
        .modelContainer(for: FocusSession.self)
    }

    private var colorScheme: ColorScheme? {
        switch appTheme {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }
}
