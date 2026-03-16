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
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "History",
                    subtitle: "Review previous check-ins and recent recovery patterns.",
                    systemImage: "clock.arrow.circlepath"
                )

                if entries.isEmpty {
                    EmptyStateCard(
                        title: "No check-ins yet",
                        message: "Your daily entries will appear here once you start tracking.",
                        systemImage: "calendar.badge.plus"
                    )
                } else {
                    LazyVStack(spacing: 14) {
                        ForEach(entries, id: \.id) { entry in
                            DailyCheckInSummaryCard(entry: entry)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { HistoryView() }
}
