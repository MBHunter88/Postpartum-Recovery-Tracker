import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var appStates: [AppState]
    @Query private var profiles: [UserProfile]

    @State private var step: Step = .agreement
    @State private var hasAgreed = false
    @State private var name = ""
    @State private var includeDeliveryDate = true
    @State private var deliveryDate = Date()
    @State private var careTeamName = ""
    @State private var careTeamRole = ""
    @State private var careTeamPhone = ""
    @State private var careTeamEmail = ""
    @State private var saveErrorMessage: String?
    @State private var heroIndex = 0

    enum Step {
        case agreement
        case profile
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard

                if step == .agreement {
                    agreementStep
                } else {
                    profileStep
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .onAppear(perform: configureInitialStep)
        .alert("Unable to continue", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    private var headerCard: some View {
        VStack(spacing: 18) {
            TabView(selection: $heroIndex) {
                ForEach(Array(heroSlides.enumerated()), id: \.offset) { index, slide in
                    VStack(spacing: 14) {
                        Image(systemName: slide.systemImage)
                            .font(.system(size: 34))
                            .foregroundStyle(slide.tint)
                            .frame(width: 72, height: 72)
                            .background(slide.tint.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .accessibilityHidden(true)

                        Text(slide.title)
                            .appStyle(.screenTitle)
                            .multilineTextAlignment(.center)

                        Text(slide.subtitle)
                            .appStyle(.supporting)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .frame(height: 250)
        }
        .frame(maxWidth: .infinity)
        .calmCard()
    }

    private var agreementStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            agreementCard(title: "Medical Disclaimer", bodyText: AgreementContent.medicalDisclaimer)
            agreementCard(title: "Privacy Policy", bodyText: AgreementContent.privacyPolicy)
            agreementCard(title: "Liability Waiver", bodyText: AgreementContent.liabilityWaiver)

            VStack(alignment: .leading, spacing: 16) {
                ToggleCard(isOn: $hasAgreed) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I have read and agree to these terms")
                            .appStyle(.bodyStrong)
                        Text("You’ll only need to do this once on this device.")
                            .appStyle(.supporting)
                    }
                }
                .accessibilityIdentifier("onboarding.agreeToggle")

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

                Button("Continue", action: saveAgreement)
                    .buttonStyle(CalmPrimaryButtonStyle())
                    .disabled(!hasAgreed)
                    .accessibilityIdentifier("onboarding.continueButton")
            }
            .calmCard()
        }
    }

    private var profileStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 16) {
                FormSectionTitle(
                    title: "Getting Started",
                    detail: "A profile helps personalize your home screen, summaries, care team support, and contacts."
                )

                TextField("Your name", text: $name)
                    .textFieldStyle(CalmTextInputStyle())
                    .accessibilityIdentifier("onboarding.nameField")

                Toggle("Add delivery date", isOn: $includeDeliveryDate)
                    .tint(AppTheme.primary)
                    .accessibilityIdentifier("onboarding.deliveryDateToggle")

                if includeDeliveryDate {
                    DatePicker("Delivery date", selection: $deliveryDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .accessibilityIdentifier("onboarding.deliveryDatePicker")
                }
            }
            .calmCard()

            VStack(alignment: .leading, spacing: 16) {
                FormSectionTitle(
                    title: "Care Team",
                    detail: "Add one care team contact now so alerts and summaries are easier to act on later."
                )

                TextField("Care team name", text: $careTeamName)
                    .textFieldStyle(CalmTextInputStyle())

                TextField("Role or title", text: $careTeamRole)
                    .textFieldStyle(CalmTextInputStyle())

                TextField("Phone", text: $careTeamPhone)
                    .keyboardType(.phonePad)
                    .textFieldStyle(CalmTextInputStyle())

                TextField("Email", text: $careTeamEmail)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(CalmTextInputStyle())
            }
            .calmCard()

            VStack(spacing: 12) {
                Button("Create Profile", action: createProfile)
                    .buttonStyle(CalmPrimaryButtonStyle())
                    .disabled(trimmedName.isEmpty)
                    .accessibilityIdentifier("onboarding.createProfileButton")

                Button("Maybe Later", action: skipProfile)
                    .buttonStyle(CalmSecondaryButtonStyle())
                    .accessibilityIdentifier("onboarding.skipProfileButton")
            }
        }
    }

    private func agreementCard(title: String, bodyText: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .appStyle(.sectionTitle)
            Text(bodyText)
                .appStyle(.supporting)
        }
        .calmCard()
    }

    private var heroSlides: [(title: String, subtitle: String, systemImage: String, tint: Color)] {
        if step == .agreement {
            return [
                ("A calm place to check in", "Track recovery gently, one day at a time, without adding more noise to your day.", "heart.text.square.fill", AppTheme.primary),
                ("Private by default", "Your information stays on this device unless you choose to share a summary yourself.", "hand.raised.square.fill", AppTheme.secondary),
                ("Clear support when something changes", LocalizedCopy.Onboarding.emergencySupportSlide, "cross.case.circle.fill", AppTheme.warning)
            ]
        }

        return [
            ("Make it yours", "A few details will help the app feel more personal and more useful from the start.", "person.crop.circle.badge.plus", AppTheme.primary),
            ("Add your care team early", "Saving a contact now makes it easier to text or email a summary later.", "person.2.wave.2.fill", AppTheme.secondary)
        ]
    }

    private var sharedAppState: AppState? {
        appStates.first(where: { $0.id == AppState.sharedID }) ?? appStates.first
    }

    private var hasPersistedAgreement: Bool {
        guard let state = sharedAppState else { return false }
        return state.hasAcceptedMedicalDisclaimer &&
            state.hasAcceptedPrivacyPolicy &&
            state.hasAcceptedLiabilityWaiver
    }

    private var saveErrorPresented: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func configureInitialStep() {
        if hasPersistedAgreement {
            step = .profile
        } else {
            step = .agreement
        }
    }

    private func saveAgreement() {
        let state = sharedAppState ?? AppState(id: AppState.sharedID)
        if sharedAppState == nil {
            modelContext.insert(state)
        }

        state.isLocalOnlyStorage = true
        state.hasAcceptedMedicalDisclaimer = true
        state.hasAcceptedPrivacyPolicy = true
        state.hasAcceptedLiabilityWaiver = true

        do {
            try modelContext.save()
            if profiles.isEmpty && !(state.hasCompletedProfilePrompt) {
                step = .profile
            }
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func createProfile() {
        if includeDeliveryDate && Calendar.current.startOfDay(for: deliveryDate) > Calendar.current.startOfDay(for: Date()) {
            saveErrorMessage = "Delivery date cannot be in the future."
            return
        }

        if let validationMessage = careTeamValidationMessage {
            saveErrorMessage = validationMessage
            return
        }

        let profile = profiles.first ?? UserProfile()
        if profiles.first == nil {
            modelContext.insert(profile)
        }

        profile.name = trimmedName
        profile.deliveryDate = includeDeliveryDate ? deliveryDate : nil
        let initialCareTeamContact = CareTeamContact(
            name: normalizedText(careTeamName),
            role: normalizedText(careTeamRole),
            phone: normalizedPhone(careTeamPhone),
            email: normalizedEmail(careTeamEmail)
        )
        profile.careTeam = initialCareTeamContact.hasAnyValue ? [initialCareTeamContact] : []
        profile.careTeamPrimaryName = ""
        profile.careTeamPrimaryRole = ""
        profile.careTeamPrimaryPhone = ""
        profile.careTeamPrimaryEmail = ""
        profile.careTeamSecondaryName = ""
        profile.careTeamSecondaryRole = ""
        profile.careTeamSecondaryPhone = ""
        profile.careTeamSecondaryEmail = ""
        profile.medicalProviderName = ""
        profile.medicalProviderPhone = ""
        profile.doulaName = ""
        profile.doulaPhone = ""

        let state = sharedAppState ?? AppState(id: AppState.sharedID)
        if sharedAppState == nil {
            modelContext.insert(state)
        }

        state.hasCompletedProfilePrompt = true
        state.hasAcceptedMedicalDisclaimer = true
        state.hasAcceptedPrivacyPolicy = true
        state.hasAcceptedLiabilityWaiver = true

        do {
            try modelContext.save()
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func skipProfile() {
        let state = sharedAppState ?? AppState(id: AppState.sharedID)
        if sharedAppState == nil {
            modelContext.insert(state)
        }

        state.hasCompletedProfilePrompt = true

        do {
            try modelContext.save()
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private var careTeamValidationMessage: String? {
        let trimmedName = normalizedText(careTeamName)
        let trimmedEmail = normalizedEmail(careTeamEmail)
        let digits = careTeamPhone.filter { $0.isNumber }

        if !trimmedName.isEmpty && digits.isEmpty && trimmedEmail.isEmpty {
            return "Add a phone number or email for your care team contact, or leave the contact blank for now."
        }

        if trimmedName.isEmpty && (!digits.isEmpty || !trimmedEmail.isEmpty) {
            return "Add a name for your care team contact."
        }

        if !digits.isEmpty && digits.count < 10 {
            return "Care team phone numbers should include at least 10 digits."
        }

        if !trimmedEmail.isEmpty && !trimmedEmail.contains("@") {
            return "Enter a valid care team email address."
        }

        return nil
    }

    private func normalizedText(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    private func normalizedPhone(_ value: String) -> String {
        let digits = value.filter { $0.isNumber }
        return digits
    }

    private func normalizedEmail(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

#Preview {
    NavigationStack {
        OnboardingFlowView()
    }
    .modelContainer(PersistenceController.inMemory())
}
