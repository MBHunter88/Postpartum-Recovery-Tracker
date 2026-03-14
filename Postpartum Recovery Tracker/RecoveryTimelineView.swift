import SwiftUI
import SwiftData

struct RecoveryTimelineView: View {
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var dailyCheckIns: [DailyCheckIn]

    var body: some View {
        List {
            let days = sortedDays
            ForEach(days, id: \.self) { day in
                let entries = groupedEntries[day] ?? []
                Section(header: Text(day.formatted(date: .abbreviated, time: .omitted))) {
                    ForEach(entries) { entry in
                        timelineRow(for: entry)
                    }
                }
            }
        }
        .navigationTitle("Recovery Timeline")
        .listStyle(.grouped)
    }

    private var sortedDays: [Date] {
        let keys = groupedEntries.keys
        let sorted = keys.sorted()
        return Array(sorted.reversed())
    }

    private var groupedEntries: [Date: [DailyCheckIn]] {
        Dictionary(grouping: dailyCheckIns) { entry in
            Calendar.current.startOfDay(for: entry.date)
        }
    }

    @ViewBuilder
    private func timelineRow(for entry: DailyCheckIn) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Pain: \(entry.painScore)", systemImage: "bolt.heart")
                Spacer()
                Label(entry.bleedingLevel.displayName, systemImage: "drop.fill")
                Spacer()
                Label(entry.mood.friendlyName, systemImage: "face.smiling")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let notes = entry.notes, !notes.isEmpty {
                Text(notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        RecoveryTimelineView()
    }
}
