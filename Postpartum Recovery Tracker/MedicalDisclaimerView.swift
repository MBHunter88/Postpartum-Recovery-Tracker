import SwiftUI
import SwiftData

struct MedicalDisclaimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var appStates: [AppState]

    let onAccepted: (() -> Void)?

    @State private var hasAgreed = false
    @State private var saveErrorMessage: String?

    init(onAccepted: (() -> Void)? = nil) {
        self.onAccepted = onAccepted
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Important Information",
                    subtitle: AgreementContent.subtitle,
                    systemImage: "doc.text.magnifyingglass"
                )

                LaunchAgreementCard(
                    title: "Medical Disclaimer",
                    bodyText: AgreementContent.medicalDisclaimer
                )

                LaunchAgreementCard(
                    title: "Privacy Policy",
                    bodyText: AgreementContent.privacyPolicy
                )

                LaunchAgreementCard(
                    title: "Liability Waiver",
                    bodyText: AgreementContent.liabilityWaiver
                )

                VStack(alignment: .leading, spacing: 16) {
                    ToggleCard(isOn: $hasAgreed) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I have read and agree to these terms")
                                .appStyle(.bodyStrong)
                            Text("You must agree before continuing to use the app.")
                                .appStyle(.supporting)
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your data stays on this device")
                            .appStyle(.bodyStrong)
                        Text(LocalizedCopy.Agreement.localOnlyNotice)
                            .appStyle(.supporting)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.highlight.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    if !hasProfile {
                        Text("Without a saved profile, this agreement will appear again the next time the app launches.")
                            .appStyle(.supporting)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.highlight.opacity(0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    Button("Agree and Continue", action: accept)
                        .buttonStyle(CalmPrimaryButtonStyle())
                        .disabled(!hasAgreed)
                }
                .calmCard()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .alert("Unable to Save Preferences", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    private func accept() {
        let state = sharedAppState ?? AppState(id: AppState.sharedID)
        if sharedAppState == nil {
            modelContext.insert(state)
        }

        state.isLocalOnlyStorage = true

        if hasProfile {
            state.hasAcceptedMedicalDisclaimer = true
            state.hasAcceptedPrivacyPolicy = true
            state.hasAcceptedLiabilityWaiver = true
        } else {
            state.hasAcceptedMedicalDisclaimer = false
            state.hasAcceptedPrivacyPolicy = false
            state.hasAcceptedLiabilityWaiver = false
        }

        do {
            try modelContext.save()
            onAccepted?()
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private var hasProfile: Bool {
        profiles.first != nil
    }

    private var sharedAppState: AppState? {
        appStates.first(where: { $0.id == AppState.sharedID }) ?? appStates.first
    }

    private var saveErrorPresented: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }
}

enum AgreementContent {
    static let subtitle = LocalizedCopy.Agreement.subtitle
    static let medicalDisclaimer = LocalizedCopy.Agreement.medicalDisclaimer
    static let privacyPolicy = LocalizedCopy.Agreement.privacyPolicy
    static let liabilityWaiver = LocalizedCopy.Agreement.liabilityWaiver
}

private struct LaunchAgreementCard: View {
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
    return MedicalDisclaimerView()
        .modelContainer(PersistenceController.inMemory())
}
