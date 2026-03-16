import SwiftUI

struct AgreementConsentView: View {
    let title: String
    let actionTitle: String
    let onAgree: () -> Void
    let onCancel: (() -> Void)?

    @State private var hasAgreed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: title,
                    subtitle: AgreementContent.subtitle,
                    systemImage: "doc.text.magnifyingglass"
                )

                AgreementSectionCard(
                    title: "Medical Disclaimer",
                    bodyText: AgreementContent.medicalDisclaimer
                )

                AgreementSectionCard(
                    title: "Privacy Policy",
                    bodyText: AgreementContent.privacyPolicy
                )

                AgreementSectionCard(
                    title: "Liability Waiver",
                    bodyText: AgreementContent.liabilityWaiver
                )

                ToggleCard(isOn: $hasAgreed) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I have read and agree to these terms")
                            .appStyle(.bodyStrong)
                        Text("You must agree before continuing to use the app.")
                            .appStyle(.supporting)
                    }
                }

                VStack(spacing: 12) {
                    Button(actionTitle, action: onAgree)
                        .buttonStyle(CalmPrimaryButtonStyle())
                        .disabled(!hasAgreed)

                    if let onCancel {
                        Button("Cancel", action: onCancel)
                            .buttonStyle(CalmSecondaryButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }
}

private struct AgreementSectionCard: View {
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
    AgreementConsentView(
        title: "Agreements",
        actionTitle: "Agree and Continue",
        onAgree: {},
        onCancel: {}
    )
}
