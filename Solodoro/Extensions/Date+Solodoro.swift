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
}
