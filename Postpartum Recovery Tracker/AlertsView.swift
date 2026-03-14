//
//  AlertsView.swift
//  Postpartum Recovery Tracker
//
//  Lists generated alerts to verify persistence.
//

import SwiftUI
import SwiftData

struct AlertsView: View {
    @Query(sort: \Alert.timestamp, order: .reverse) private var alerts: [Alert]

    var body: some View {
        List(alerts, id: \.id) { alert in
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(alert.reason)
                        .font(.headline)
                    Text(alert.timestamp.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                LevelBadge(level: alert.level)
            }
        }
        .navigationTitle("Alerts")
    }
}

private struct LevelBadge: View {
    let level: AlertLevel
    var body: some View {
        Text(label)
            .font(.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
    private var label: String {
        switch level { case .info: return "Info"; case .attention: return "Attention"; case .urgent: return "Urgent" }
    }
    private var color: Color {
        switch level { case .info: return .blue; case .attention: return .orange; case .urgent: return .red }
    }
}

#Preview {
    NavigationStack { AlertsView() }
}
