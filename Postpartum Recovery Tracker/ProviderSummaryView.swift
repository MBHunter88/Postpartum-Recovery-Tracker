import SwiftUI
import SwiftData

struct ProviderSummaryMetrics {
    let averagePain: Int
    let alertsCount: Int
    let moodSummary: String

    init(checkIns: [DailyCheckIn], alerts: [Alert], referenceDate: Date = Date()) {
        let calendar = Calendar.current
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: referenceDate) ?? referenceDate
        let recentCheckIns = checkIns.filter { $0.date >= sevenDaysAgo }
        let recentAlerts = alerts.filter { $0.timestamp >= sevenDaysAgo }

        if recentCheckIns.isEmpty {
            averagePain = 0
            moodSummary = "No data"
        } else {
            let totalPain = recentCheckIns.reduce(0) { $0 + $1.painScore }
            averagePain = Int((Double(totalPain) / Double(recentCheckIns.count)).rounded())

            var frequency: [Mood: Int] = [:]
            for mood in recentCheckIns.map(\.mood) {
                frequency[mood, default: 0] += 1
            }
            moodSummary = frequency.max(by: { $0.value < $1.value })?.key.friendlyName ?? "No data"
        }

        alertsCount = recentAlerts.count
    }

    var summaryText: String {
        "In the last 7 days, average pain was \(averagePain). Alerts count: \(alertsCount). Most frequent mood: \(moodSummary)."
    }
}

struct ProviderSummaryView: View {
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var dailyCheckIns: [DailyCheckIn]
    @Query(sort: \Alert.timestamp, order: .reverse) private var alerts: [Alert]

    private var metrics: ProviderSummaryMetrics {
        ProviderSummaryMetrics(checkIns: dailyCheckIns, alerts: alerts)
    }

    var body: some View {
        ScrollView {
            Text(metrics.summaryText)
                .padding()
                .multilineTextAlignment(.leading)
        }
        .navigationTitle("Provider Summary")
    }
}

#Preview {
    NavigationStack {
        ProviderSummaryView()
    }
}
