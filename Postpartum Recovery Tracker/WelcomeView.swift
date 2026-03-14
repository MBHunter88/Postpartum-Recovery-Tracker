import SwiftUI
import SwiftData

struct WelcomeView: View {
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var recent: [DailyCheckIn]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    //TODO: Implement user profile for personalization
                    Text("Welcome back")
                        .font(.largeTitle).bold()
                    Text("How are you feeling today?")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                NavigationLink {
                    CheckInFlowView()
                } label: {
                    Text("Start Daily Check-In")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Trends")
                        .font(.headline)
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Bleeding: \(bleedingTrend)", systemImage: "drop.fill")
                        Label("Mood: \(moodTrend)", systemImage: "face.smiling")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    NavigationLink(destination: HistoryView()) {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    }
                    NavigationLink(destination: AlertsView()) {
                        Label("Alerts", systemImage: "exclamationmark.triangle")
                    }
                    NavigationLink(destination: RecoveryTimelineView()) {
                        Label("Recovery Timeline", systemImage: "calendar")
                    }
                    NavigationLink(destination: ProviderSummaryView()) {
                        Label("Provider/Doula Summary", systemImage: "doc.text")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("")
    }

    // MARK: - Trends (simple placeholders)
    private var lastWeek: [DailyCheckIn] {
        Array(recent.prefix(7))
    }

    //TODO: add simple sleep tracking
    //private var sleepTrend: String { "improving" } // placeholder until sleep is tracked

    private var bleedingTrend: String {
        let anyHeavy = lastWeek.contains { $0.bleedingLevel == .heavy }
        return anyHeavy ? "watching" : "normal range"
    }

    private var moodTrend: String {
        guard !lastWeek.isEmpty else { return "stable" }
        let countStable = lastWeek.filter { $0.mood == .okay || $0.mood == .good }.count
        return countStable >= lastWeek.count / 2 ? "stable" : "variable"
    }
}

#Preview {
    NavigationStack { WelcomeView() }
}
