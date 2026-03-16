import SwiftUI

struct PrivacyDataInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Privacy And Data",
                    subtitle: LocalizedCopy.Privacy.screenSubtitle,
                    systemImage: "hand.raised.square.fill"
                )

                PrivacyInfoCard(
                    title: "Local Storage",
                    bodyText: LocalizedCopy.Privacy.localStorage
                )

                PrivacyInfoCard(
                    title: "Sharing",
                    bodyText: LocalizedCopy.Privacy.sharing
                )

                PrivacyInfoCard(
                    title: "Reminders",
                    bodyText: LocalizedCopy.Privacy.reminders
                )

                PrivacyInfoCard(
                    title: "Resetting Data",
                    bodyText: LocalizedCopy.Privacy.resettingData
                )

                PrivacyInfoCard(
                    title: "Important Limits",
                    bodyText: LocalizedCopy.Privacy.importantLimits
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Privacy And Data")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PrivacyInfoCard: View {
    let title: String
    let bodyText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .appStyle(.sectionTitle)
            Text(bodyText)
                .appStyle(.supporting)
        }
        .calmCard()
    }
}

#Preview {
    NavigationStack {
        PrivacyDataInfoView()
    }
}
