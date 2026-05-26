import Foundation

extension Date {
    var hourBucket: Int {
        let hour = Calendar.current.component(.hour, from: self)
        return switch hour {
        case 6..<11: 0
        case 11..<15: 1
        case 15..<19: 2
        default: 3
        }
    }

    var bucketLabel: String {
        switch hourBucket {
        case 0: String(localized: "bucket_morning")
        case 1: String(localized: "bucket_midday")
        case 2: String(localized: "bucket_afternoon")
        default: String(localized: "bucket_evening")
        }
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func minutesSince(_ other: Date) -> Int {
        Int(timeIntervalSince(other) / 60.0)
    }
}
