import Foundation

enum EnergyLevel: Int, CaseIterable {
    case drained = 1
    case neutral = 2
    case good = 3
    case energized = 4

    var symbolName: String {
        switch self {
        case .drained: "battery.0"
        case .neutral: "circle.dotted"
        case .good: "circle.fill"
        case .energized: "bolt.fill"
        }
    }

    var localizedName: String {
        switch self {
        case .drained: String(localized: "energy_drained")
        case .neutral: String(localized: "energy_neutral")
        case .good: String(localized: "energy_good")
        case .energized: String(localized: "energy_energized")
        }
    }
}
