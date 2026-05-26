import Foundation

enum ContextBuilder {
    static func build(from sessions: [FocusSession]) -> FocusContext {
        FocusContext.current(allSessions: sessions)
    }
}
