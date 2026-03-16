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
        if alertsCount == 0 && averagePain == 0 && moodSummary == "No data" {
            return "No check-ins were recorded in the last 7 days."
        }

        let alertText = alertsCount == 1 ? "1 alert was noted" : "\(alertsCount) alerts were noted"
        return "Over the last 7 days, average pain was \(averagePain) out of 10, \(alertText), and the most common mood check-in was “\(moodSummary).”"
    }
}

struct ProviderSummaryView: View {
    @Environment(\.openURL) private var openURL
    @Query private var profiles: [UserProfile]
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var dailyCheckIns: [DailyCheckIn]
    @Query(sort: \Alert.timestamp, order: .reverse) private var alerts: [Alert]
    private let metricColumns = [
        GridItem(.adaptive(minimum: 110), spacing: 12)
    ]

    var body: some View {
        let metrics = ProviderSummaryMetrics(checkIns: dailyCheckIns, alerts: alerts)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Provider Summary",
                    subtitle: providerSummarySubtitle,
                    systemImage: "cross.case.fill"
                )

                VStack(alignment: .leading, spacing: 14) {
                    Text("Last 7 Days")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textPrimary)

                    LazyVGrid(columns: metricColumns, alignment: .leading, spacing: 12) {
                        SummaryMetricCard(
                            title: "Average pain",
                            value: "\(metrics.averagePain)",
                            systemImage: "bolt.heart.fill",
                            tint: AppTheme.warning
                        )
                        SummaryMetricCard(
                            title: "Alerts",
                            value: "\(metrics.alertsCount)",
                            systemImage: "bell.badge.fill",
                            tint: AppTheme.primary
                        )
                        SummaryMetricCard(
                            title: "Common mood",
                            value: metrics.moodSummary,
                            systemImage: "face.smiling.fill",
                            tint: AppTheme.secondary
                        )
                    }
                }
                .calmCard()

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Shareable Summary")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)

                        Spacer()

                        ShareLink(item: metrics.summaryText) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.primary)
                        }
                    }

                    if !careTeamContacts.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Send To Care Team")
                                .appStyle(.caption, color: AppTheme.primary)

                            ForEach(careTeamContacts) { contact in
                                CareTeamSendRow(
                                    contact: contact,
                                    onText: { openText(for: contact) },
                                    onEmail: { openEmail(for: contact) }
                                )
                            }
                        }
                    }

                    Text(metrics.summaryText)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(AppTheme.highlight.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .calmCard()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Provider Summary")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var providerSummarySubtitle: String {
        let providerName = careTeamContacts.first?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if !providerName.isEmpty {
            return "A concise snapshot to review before appointments or messages with \(providerName)."
        }

        return "A concise snapshot to review before appointments or portal messages."
    }

    private var careTeamContacts: [CareTeamContact] {
        profiles.first?.careTeamContacts ?? []
    }

    private func openText(for contact: CareTeamContact) {
        ContactActionRouter.openTextMessage(
            to: contact.phone,
            body: ProviderSummaryMetrics(checkIns: dailyCheckIns, alerts: alerts).summaryText
        )
    }

    private func openEmail(for contact: CareTeamContact) {
        let email = contact.email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !email.isEmpty else { return }
        let subject = "Postpartum recovery summary".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let body = ProviderSummaryMetrics(checkIns: dailyCheckIns, alerts: alerts).summaryText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:\(email)?subject=\(subject)&body=\(body)") {
            openURL(url)
        }
    }
}

#Preview {
    NavigationStack {
        ProviderSummaryView()
    }
}

private struct CareTeamSendRow: View {
    let contact: CareTeamContact
    let onText: () -> Void
    let onEmail: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(contact.displayTitle)
                    .appStyle(.bodyStrong)
                Text(contact.email.isEmpty ? contact.phone : contact.email)
                    .appStyle(.supporting)
            }

            Spacer()

            if !contact.phone.filter({ $0.isNumber }).isEmpty {
                Button("Text", action: onText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(AppTheme.highlight)
                    .clipShape(Capsule())
            }

            if !contact.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Button("Email", action: onEmail)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(AppTheme.highlight)
                    .clipShape(Capsule())
            }
        }
    }
}

private struct SummaryMetricCard: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppTheme.highlight.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
