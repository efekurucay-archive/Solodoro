import SwiftUI
import Charts

struct HourlyChart: View {
    let data: [(String, Double)]

    var body: some View {
        Chart(Array(data.enumerated()), id: \.offset) { _, item in
            BarMark(
                x: .value("Bucket", item.0),
                y: .value("Reward", item.1)
            )
            .foregroundStyle(Color.solodoroAccent)
            .cornerRadius(4)
        }
        .chartYScale(domain: 0...1)
        .frame(height: 200)
    }
}
