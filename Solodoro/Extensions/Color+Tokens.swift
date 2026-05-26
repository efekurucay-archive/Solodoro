import SwiftUI

extension Color {
    static let backgroundPrimary = Color("BackgroundPrimary")
    static let backgroundSecondary = Color("BackgroundSecondary")
    static let solodoroAccent = Color("Accent")
    static let accentSecondary = Color("AccentSecondary")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let textTertiary = Color("TextTertiary")
    static let solodoroDivider = Color("Divider")
    static let solodoroWarning = Color("Warning")
}

extension ShapeStyle where Self == Color {
    static var backgroundPrimary: Color { .backgroundPrimary }
    static var backgroundSecondary: Color { .backgroundSecondary }
    static var solodoroAccent: Color { .solodoroAccent }
    static var textPrimary: Color { .textPrimary }
    static var textSecondary: Color { .textSecondary }
}
