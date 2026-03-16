import SwiftUI
import SwiftData

struct RecoveryTimelineView: View {
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var dailyCheckIns: [DailyCheckIn]

    var body: some View {
        let groupedEntries = groupedEntriesByDay
        let sortedDays = groupedEntries.keys.sorted(by: >)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Recovery Timeline",
                    subtitle: "See day-by-day check-ins in one calm, readable view.",
                    systemImage: "calendar.badge.clock"
                )

                if sortedDays.isEmpty {
                    EmptyStateCard(
                        title: "Your timeline will build over time",
                        message: "Once you add check-ins, they will be gathered here day by day.",
                        systemImage: "calendar"
                    )
                } else {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        ForEach(sortedDays, id: \.self) { day in
                            let entries = groupedEntries[day] ?? []
                            VStack(alignment: .leading, spacing: 12) {
                                Text(day.formatted(date: .abbreviated, time: .omitted))
                                    .font(.headline)
                                    .foregroundStyle(AppTheme.textPrimary)

                                ForEach(entries) { entry in
                                    timelineRow(for: entry)
                                }
                            }
                            .calmCard()
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Recovery Timeline")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var groupedEntriesByDay: [Date: [DailyCheckIn]] {
        Dictionary(grouping: dailyCheckIns) { entry in
            Calendar.current.startOfDay(for: entry.date)
        }
    }

    @ViewBuilder
    private func timelineRow(for entry: DailyCheckIn) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Pain \(entry.painScore)", systemImage: "bolt.heart.fill")
                Spacer()
                Label(entry.bleedingLevel.displayName, systemImage: "drop.fill")
                Spacer()
                Label(entry.mood.friendlyName, systemImage: "face.smiling.fill")
            }
            .font(.subheadline)
            .foregroundStyle(AppTheme.textSecondary)

            if let notes = entry.notes, !notes.isEmpty {
                Text(notes)
                    .font(.footnote)
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.top, 4)
            }
        }
        .padding(14)
        .background(AppTheme.highlight.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        RecoveryTimelineView()
    }
}
