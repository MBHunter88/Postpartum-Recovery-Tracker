//
//  HistoryView.swift
//  Postpartum Recovery Tracker
//
//  Lists recent DailyCheckIn entries to verify persistence.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var entries: [DailyCheckIn]

    var body: some View {
        List(entries, id: \.id) { e in
            VStack(alignment: .leading, spacing: 4) {
                Text(e.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.headline)
                HStack(spacing: 12) {
                    Label("Pain: \(e.painScore)", systemImage: "bolt.heart")
                    Label("Mood: \(e.mood.friendlyName)", systemImage: "face.smiling")
                    Label(e.bleedingLevel.displayName, systemImage: "drop.fill")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("History")
    }
}

#Preview {
    NavigationStack { HistoryView() }
}
