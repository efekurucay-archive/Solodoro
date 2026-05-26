import SwiftData

enum ICloudService {
    static func modelConfiguration(isPremium: Bool) -> ModelConfiguration {
        ModelConfiguration(
            schema: Schema([FocusSession.self]),
            isStoredInMemoryOnly: false,
            cloudKitDatabase: isPremium ? .automatic : .none
        )
    }
}
