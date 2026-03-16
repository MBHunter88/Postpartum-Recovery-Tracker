//
//  AlertsView.swift
//  Postpartum Recovery Tracker
//
//  Lists generated alerts to verify persistence.
//

import SwiftUI
import SwiftData

struct AlertsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Query(sort: \Alert.timestamp, order: .reverse) private var alerts: [Alert]
    @Query private var profiles: [UserProfile]
    @State private var saveErrorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Alerts",
                    subtitle: LocalizedCopy.Alerts.screenSubtitle,
                    systemImage: "bell.badge.fill"
                )

                if alerts.isEmpty {
                    EmptyStateCard(
                        title: "No alerts right now",
                        message: "If a check-in raises concern, guidance will appear here for easy review.",
                        systemImage: "checkmark.shield"
                    )
                } else {
                    if !unresolvedAlerts.isEmpty {
                        AlertSectionHeader(
                            title: "Needs Follow-Up",
                            subtitle: "These alerts are still open and worth reviewing."
                        )

                        LazyVStack(spacing: 14) {
                            ForEach(unresolvedAlerts, id: \.id) { alert in
                                AlertCard(
                                    alert: alert,
                                    providerPhone: providerPhone,
                                    emergencyPhone: emergencyPhone,
                                    onCallProvider: { call(phone: providerPhone) },
                                    onCallEmergencyContact: { call(phone: emergencyPhone) },
                                    onToggleResolved: { toggleResolvedState(for: alert) }
                                )
                            }
                        }
                    }

                    if !resolvedAlerts.isEmpty {
                        AlertSectionHeader(
                            title: "Resolved",
                            subtitle: "These alerts were acknowledged and marked complete."
                        )

                        LazyVStack(spacing: 14) {
                            ForEach(resolvedAlerts, id: \.id) { alert in
                                AlertCard(
                                    alert: alert,
                                    providerPhone: providerPhone,
                                    emergencyPhone: emergencyPhone,
                                    onCallProvider: { call(phone: providerPhone) },
                                    onCallEmergencyContact: { call(phone: emergencyPhone) },
                                    onToggleResolved: { toggleResolvedState(for: alert) }
                                )
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Alerts")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Unable to update alert", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    private var unresolvedAlerts: [Alert] {
        alerts.filter { !$0.resolved }
    }

    private var resolvedAlerts: [Alert] {
        alerts.filter(\.resolved)
    }

    private var saveErrorPresented: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }

    private var providerPhone: String? {
        sanitizedPhoneNumber(from: profiles.first?.preferredCareTeamContact.phone)
    }

    private var emergencyPhone: String? {
        sanitizedPhoneNumber(from: profiles.first?.effectiveEmergencyContactPhone)
    }

    private func toggleResolvedState(for alert: Alert) {
        alert.resolved.toggle()

        do {
            try modelContext.save()
        } catch {
            alert.resolved.toggle()
            saveErrorMessage = error.localizedDescription
        }
    }

    private func call(phone: String?) {
        guard let phone, let url = URL(string: "tel:\(phone)") else {
            return
        }

        openURL(url)
    }

    private func sanitizedPhoneNumber(from rawPhone: String?) -> String? {
        guard let rawPhone else { return nil }
        let cleaned = rawPhone.filter { $0.isNumber }
        return cleaned.isEmpty ? nil : cleaned
    }
}

private struct AlertSectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .appStyle(.sectionTitle)
            Text(subtitle)
                .appStyle(.supporting)
        }
    }
}

private struct LevelBadge: View {
    let level: AlertLevel
    var body: some View {
        Text(label)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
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

private struct AlertCard: View {
    let alert: Alert
    let providerPhone: String?
    let emergencyPhone: String?
    let onCallProvider: () -> Void
    let onCallEmergencyContact: () -> Void
    let onToggleResolved: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundStyle(iconColor)
                    .frame(width: 44, height: 44)
                    .background(iconColor.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Text(alert.reason)
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer(minLength: 10)
                        LevelBadge(level: alert.level)
                    }

                    Text(guidanceText)
                        .appStyle(.supporting)

                    Text(alert.timestamp.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            if !alert.resolved {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recommended Next Step")
                        .appStyle(.caption, color: AppTheme.primary)
                    Text(actionText)
                        .appStyle(.supporting)

                    if shouldOfferProviderCall, providerPhone != nil {
                        Button("Call Care Team", action: onCallProvider)
                            .buttonStyle(CalmPrimaryButtonStyle())
                            .accessibilityIdentifier("alerts.callProviderButton")
                    }

                    if shouldOfferEmergencyContact, emergencyPhone != nil {
                        Button("Call Emergency Contact", action: onCallEmergencyContact)
                            .buttonStyle(CalmSecondaryButtonStyle())
                            .accessibilityIdentifier("alerts.callEmergencyContactButton")
                    }
                }
                .padding(14)
                .background(AppTheme.highlight.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            if alert.resolved {
                Button("Mark As Needs Follow-Up", action: onToggleResolved)
                    .buttonStyle(CalmSecondaryButtonStyle())
                    .accessibilityIdentifier("alerts.reopenButton")
            } else {
                Button("Mark As Resolved", action: onToggleResolved)
                    .buttonStyle(CalmPrimaryButtonStyle())
                    .accessibilityIdentifier("alerts.resolveButton")
            }
        }
        .calmCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("alerts.card.\(alert.triggerKey)")
    }

    private var iconName: String {
        switch alert.level {
        case .info: return "info.circle.fill"
        case .attention: return "exclamationmark.circle.fill"
        case .urgent: return "cross.case.circle.fill"
        }
    }

    private var iconColor: Color {
        switch alert.level {
        case .info: return AppTheme.secondary
        case .attention: return AppTheme.warning
        case .urgent: return Color.red
        }
    }

    private var guidanceText: String {
        switch alert.level {
        case .info:
            return "Keep an eye on this and mention it if it continues or changes."
        case .attention:
            return "Share this with your care team soon, especially if the symptom is getting worse or not easing up."
        case .urgent:
            return LocalizedCopy.Alerts.urgentGuidance
        }
    }

    private var actionText: String {
        switch alert.level {
        case .info:
            return "Keep tracking how you feel and bring it up if the pattern continues."
        case .attention:
            return providerPhone == nil
                ? "Review this with your care team soon. Add a care team phone number in Profile if you want a quick call option here."
                : "Call your care team if this symptom is getting worse, not improving, or feels concerning."
        case .urgent:
            return emergencyPhone == nil
                ? LocalizedCopy.Alerts.urgentActionNoContact
                : LocalizedCopy.Alerts.urgentActionWithContact
        }
    }

    private var shouldOfferProviderCall: Bool {
        alert.level == .attention || alert.level == .urgent
    }

    private var shouldOfferEmergencyContact: Bool {
        alert.level == .urgent
    }
}
