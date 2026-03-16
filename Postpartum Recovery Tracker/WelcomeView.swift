import SwiftUI
import SwiftData
import PhotosUI

struct WelcomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \DailyCheckIn.date, order: .reverse) private var recent: [DailyCheckIn]
    @Query(sort: \Alert.timestamp, order: .reverse) private var alerts: [Alert]
    @State private var isSupportExpanded = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection

                if hasCompletedCheckInToday {
                    checkInSpotlight
                }

                urgentSupportCard

                supportDrawer
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 120)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            bottomCheckInBar
        }
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(greetingTitle)
                        .appStyle(.screenTitle)
                    Text(greetingSubtitle)
                        .appStyle(.supporting)
                }

                Spacer()

                NavigationLink {
                    ProfileView()
                } label: {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 52, height: 52)
                        .background(AppTheme.highlight)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityLabel("Open profile")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("welcome.profileButton")
            }

            welcomeImagePanel
        }
        .calmCard()
    }

    private var checkInSpotlight: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "heart.text.square.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 48, height: 48)
                    .background(AppTheme.highlight)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Today’s Check-In")
                        .appStyle(.sectionTitle)
                }
            }

            Text("Completed today. You can update it anytime if something changes.")
                .appStyle(.supportingStrong, color: AppTheme.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.highlight.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            if let todaysEntry {
                DailyCheckInSummaryCard(entry: todaysEntry)
                    .padding(.top, 4)
            }
        }
        .calmCard()
    }

    private var supportDrawer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isSupportExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Recovery Tools")
                            .appStyle(.sectionTitle)
                        Text("History, guidance, and summaries are always here when you want them.")
                            .appStyle(.supporting)
                    }

                    Spacer()

                    Image(systemName: isSupportExpanded ? "chevron.down.circle.fill" : "chevron.up.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppTheme.primary)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Recovery tools")
            .accessibilityHint("Expand or collapse recovery tools")

            if isSupportExpanded {
                VStack(spacing: 12) {
                    DestinationRow(
                        title: "History",
                        subtitle: "Review past check-ins and symptom notes.",
                        systemImage: "clock.arrow.circlepath",
                        tint: AppTheme.primary
                    ) {
                        HistoryView()
                    }
                    DestinationRow(
                        title: "Alerts",
                        subtitle: "See any signs that may need attention.",
                        systemImage: "bell.badge.fill",
                        tint: AppTheme.warning
                    ) {
                        AlertsView()
                    }
                    DestinationRow(
                        title: "Recovery Timeline",
                        subtitle: "Track what’s typical through recovery.",
                        systemImage: "calendar.badge.clock",
                        tint: AppTheme.secondary
                    ) {
                        RecoveryTimelineView()
                    }
                    DestinationRow(
                        title: "Resources",
                        subtitle: "See lochia guides, symptoms, and warning signs.",
                        systemImage: "book.pages.fill",
                        tint: AppTheme.secondary
                    ) {
                        ResourcesView()
                    }
                    DestinationRow(
                        title: "Provider Summary",
                        subtitle: "Prepare notes to share with your care team.",
                        systemImage: "cross.case.fill",
                        tint: AppTheme.primary
                    ) {
                        ProviderSummaryView()
                    }
                }
                .padding(.top, 14)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .calmCard()
    }

    private var urgentSupportCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: unresolvedAlerts.isEmpty ? "waveform.path.ecg.rectangle" : "bell.badge.fill")
                    .font(.title2)
                    .foregroundStyle(unresolvedAlerts.isEmpty ? AppTheme.secondary : AppTheme.warning)
                    .frame(width: 48, height: 48)
                    .background(AppTheme.highlight)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 6) {
                    Text(unresolvedAlerts.isEmpty ? "Need to log a symptom quickly?" : "You have unresolved alerts")
                        .appStyle(.sectionTitle)
                    Text(unresolvedAlerts.isEmpty ? "Use the symptom log any time something changes before your next daily check-in." : unresolvedAlertSummary)
                        .appStyle(.supporting)
                }
            }

            NavigationLink {
                SymptomLogView()
            } label: {
                HStack {
                    Text("Log A Symptom")
                        .appStyle(.bodyStrong, color: .white)
                    Spacer()
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 18)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(AppTheme.warning)
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("welcome.logSymptomButton")
            .accessibilityHint("Open the symptom log")

            if !unresolvedAlerts.isEmpty {
                NavigationLink {
                    AlertsView()
                } label: {
                    HStack {
                        Text("Review Alerts")
                            .appStyle(.bodyStrong, color: AppTheme.primary)
                        Spacer()
                        Text("\(unresolvedAlerts.count)")
                            .appStyle(.caption, color: AppTheme.primary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(AppTheme.highlight)
                            .clipShape(Capsule())
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .background(AppTheme.highlight.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("welcome.reviewAlertsButton")
                .accessibilityHint("Review unresolved alerts")
            }
        }
        .calmCard()
    }

    private var bottomCheckInBar: some View {
        VStack(spacing: 0) {
            Divider()
                .overlay(AppTheme.accent.opacity(0.35))

            NavigationLink {
                CheckInFlowView()
            } label: {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Start Daily Check-In")
                            .appStyle(.bodyStrong, color: .white)
                        Text("Easy to reach, quick to finish.")
                            .appStyle(.caption, color: Color.white.opacity(0.86))
                    }

                    Spacer()

                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 22)
                .padding(.horizontal, 20)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(AppTheme.primary)
                )
                .shadow(color: AppTheme.primary.opacity(0.18), radius: 14, x: 0, y: 10)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .accessibilityIdentifier("welcome.dailyCheckInButton")
            .accessibilityHint("Start your daily check-in")
        }
        .background(.ultraThinMaterial)
    }

    private var hasCompletedCheckInToday: Bool {
        guard let latest = recent.first else { return false }
        return Calendar.current.isDateInToday(latest.date)
    }

    private var todaysEntry: DailyCheckIn? {
        guard let latest = recent.first, Calendar.current.isDateInToday(latest.date) else {
            return nil
        }
        return latest
    }

    private var profile: UserProfile? {
        profiles.first
    }

    private var unresolvedAlerts: [Alert] {
        alerts.filter { !$0.resolved }
    }

    private var unresolvedAlertSummary: String {
        if let latestAlert = unresolvedAlerts.first {
            return "The latest is “\(latestAlert.reason).” Review your alerts to decide what follow-up is needed."
        }

        return ""
    }

    private var greetingTitle: String {
        let storedName = profile?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return storedName.isEmpty ? "Welcome back" : "Welcome back, \(storedName)"
    }

    private var greetingSubtitle: String {
        if let deliveryDate = profile?.deliveryDate {
            let daysSinceDelivery = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: deliveryDate), to: Calendar.current.startOfDay(for: Date())).day ?? 0
            return "You are \(max(daysSinceDelivery, 0)) days into recovery."
        }

        return ""
    }
    //TODO: Either generated or user created daily affirmations and option to add photo of baby
    private var welcomeImagePanel: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.highlight.opacity(0.95),
                            AppTheme.accent.opacity(0.45)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(AppTheme.surface.opacity(0.8))
                .frame(width: 120, height: 120)
                .offset(x: 26, y: 10)

            Circle()
                .fill(AppTheme.primary.opacity(0.10))
                .frame(width: 84, height: 84)
                .offset(x: 210, y: -18)

            HStack(alignment: .bottom, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's Affirmation")
                        .appStyle(.bodyStrong)
                    Text(dailyAffirmation)
                        .appStyle(.supporting)
                }

                Spacer()

                if profile != nil {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        photoPanel
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(image == nil ? "Add welcome photo" : "Change welcome photo")
                } else {
                    NavigationLink {
                        ProfileView()
                    } label: {
                        photoPanel
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Open profile to add a welcome photo")
                }
            }
            .padding(20)
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .onChange(of: selectedPhotoItem) { _, newValue in
            guard let newValue else { return }
            Task {
                await saveWelcomePhoto(from: newValue)
            }
        }
    }

    private var image: Image? {
        if let data = profile?.welcomePhotoData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
        } else {
            nil
        }
    }

    private var photoPanel: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.surface.opacity(0.9))
                .frame(width: 78, height: 78)

            if let image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 78, height: 78)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            } else {
                Image(systemName: "photo")
                    .font(.system(size: 28))
                    .foregroundStyle(AppTheme.primary)
                    .accessibilityHidden(true)
            }
        }
    }

    private var dailyAffirmation: String {
        let early = [
            "Healing counts, even when today feels slow.",
            "Rest is part of recovery, not a detour from it.",
            "Small check-ins still matter."
        ]
        let middle = [
            "You are allowed to need care, too.",
            "Steady support can be built one ask at a time.",
            "Your body is still doing important healing work."
        ]
        let later = [
            "Recovery is not linear, and that is okay.",
            "Noticing how you feel is a form of care.",
            "You do not have to carry everything alone."
        ]

        let source: [String]
        let days = daysSinceDelivery
        if days <= 7 {
            source = early
        } else if days <= 42 {
            source = middle
        } else {
            source = later
        }

        let dayNumber = max(days, 0)
        return source[dayNumber % source.count]
    }

    private var daysSinceDelivery: Int {
        guard let deliveryDate = profile?.deliveryDate else { return 0 }
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: deliveryDate), to: Calendar.current.startOfDay(for: Date())).day ?? 0
    }

    private func saveWelcomePhoto(from item: PhotosPickerItem) async {
        guard let profile else { return }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else { return }
            profile.welcomePhotoData = data
            try modelContext.save()
        } catch {
            selectedPhotoItem = nil
        }
    }
}

#Preview {
    NavigationStack { WelcomeView() }
}

private struct DestinationRow<Destination: View>: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let tint: Color
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(tint)
                    .frame(width: 46, height: 46)
                    .background(tint.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .appStyle(.bodyStrong)
                    Text(subtitle)
                        .appStyle(.supporting)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .background(AppTheme.highlight.opacity(0.65))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
