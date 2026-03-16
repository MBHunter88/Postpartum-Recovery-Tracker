import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var appStates: [AppState]
    @Query private var profiles: [UserProfile]
    @Query private var dailyCheckIns: [DailyCheckIn]
    @Query private var symptomEvents: [SymptomEvent]
    @Query private var alerts: [Alert]

    @State private var name = ""
    @State private var includeBirthDate = false
    @State private var birthDate = Date()
    @State private var includeDeliveryDate = false
    @State private var deliveryDate = Date()
    @State private var careTeamContacts: [CareTeamContact] = []
    @State private var emergencyContactName = ""
    @State private var emergencyContactPhone = ""
    @State private var partnerContactName = ""
    @State private var partnerContactPhone = ""
    @State private var usePartnerAsEmergencyContact = false
    @State private var remindersEnabled = false
    @State private var reminderTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
    @State private var hasLoadedProfile = false
    @State private var saveConfirmation = false
    @State private var showingAgreementPopup = false
    @State private var saveErrorMessage: String?
    @State private var saveConfirmationMessage = "Your recovery and support contact information has been updated."
    @State private var showingResetConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Profile",
                    subtitle: "Store recovery details and support contacts in one place.",
                    systemImage: "person.text.rectangle.fill"
                )

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "Basics",
                        detail: "These details make summaries and recovery timing more useful."
                    )

                    TextField("Your name", text: $name)
                        .textFieldStyle(CalmTextInputStyle())

                    Toggle("Track birth date", isOn: $includeBirthDate)
                        .tint(AppTheme.primary)
                    if includeBirthDate {
                        DatePicker("Birth date", selection: $birthDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                    }

                    Toggle("Track delivery date", isOn: $includeDeliveryDate)
                        .tint(AppTheme.primary)
                    if includeDeliveryDate {
                        DatePicker("Delivery date", selection: $deliveryDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                    }
                }
                .calmCard()

                CareTeamSectionCard(
                    contacts: $careTeamContacts,
                    onAddContact: addCareTeamContact
                )

                ContactSectionCard(
                    title: "Emergency Contact",
                    subtitle: usePartnerAsEmergencyContact ? "Your spouse or birthing partner will be used as the emergency contact." : "This can be a family member, trusted friend, or anyone you may need quickly.",
                    name: $emergencyContactName,
                    phone: $emergencyContactPhone,
                    icon: "phone.badge.plus",
                    tint: AppTheme.warning,
                    isDisabled: usePartnerAsEmergencyContact
                )

                ContactSectionCard(
                    title: "Partner / Support Person",
                    subtitle: "Keep the main person helping you at home close at hand.",
                    name: $partnerContactName,
                    phone: $partnerContactPhone,
                    icon: "person.2.fill",
                    tint: AppTheme.primary
                )

                ToggleCard(isOn: $usePartnerAsEmergencyContact) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Use spouse / birthing partner as emergency contact")
                            .appStyle(.bodyStrong)
                        Text("If turned on, alerts and emergency contact actions will use this contact first.")
                            .appStyle(.supporting)
                    }
                }

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "Daily Reminder",
                        detail: "Set one gentle reminder for your daily check-in."
                    )

                    Toggle("Send a daily check-in reminder", isOn: $remindersEnabled)
                        .tint(AppTheme.primary)

                    if remindersEnabled {
                        DatePicker("Reminder time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                    }
                }
                .calmCard()

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "Reset App Data",
                        detail: "Delete local recovery data from this device and return the app to its first-run state."
                    )

                    Text("This removes your profile, check-ins, symptom logs, alerts, and reminder settings from this device.")
                        .appStyle(.supporting)

                    Button("Delete Local Data", role: .destructive) {
                        showingResetConfirmation = true
                    }
                    .buttonStyle(CalmSecondaryButtonStyle())
                }
                .calmCard()

                NavigationLink {
                    PrivacyDataInfoView()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "hand.raised.square.fill")
                            .font(.title3)
                            .foregroundStyle(AppTheme.primary)
                            .frame(width: 46, height: 46)
                            .background(AppTheme.highlight)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Privacy And Data")
                                .appStyle(.bodyStrong)
                            Text("Review how reminders, sharing, storage, and deletion work in this app.")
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

                Button("Save Profile", action: saveProfileTapped)
                    .buttonStyle(CalmPrimaryButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadProfileIfNeeded)
        .alert("Profile saved", isPresented: $saveConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(saveConfirmationMessage)
        }
        .alert("Unable to save profile", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
        .sheet(isPresented: $showingAgreementPopup) {
            AgreementConsentView(
                title: "Save Agreement to Profile",
                actionTitle: "Agree and Save Profile",
                onAgree: saveProfile,
                onCancel: { showingAgreementPopup = false }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .confirmationDialog(
            "Delete local data?",
            isPresented: $showingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Local Data", role: .destructive) {
                resetAllLocalData()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action removes all recovery information stored in the app on this device.")
        }
    }

    private var currentProfile: UserProfile? {
        profiles.first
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

    private func loadProfileIfNeeded() {
        guard !hasLoadedProfile else { return }
        defer { hasLoadedProfile = true }

        if let profile = currentProfile {
            name = profile.name
            if let storedBirthDate = profile.birthDate {
                includeBirthDate = true
                birthDate = storedBirthDate
            }
            if let storedDeliveryDate = profile.deliveryDate {
                includeDeliveryDate = true
                deliveryDate = storedDeliveryDate
            }
            careTeamContacts = profile.careTeamContacts
            emergencyContactName = profile.emergencyContactName
            emergencyContactPhone = profile.emergencyContactPhone
            partnerContactName = profile.partnerContactName
            partnerContactPhone = profile.partnerContactPhone
            usePartnerAsEmergencyContact = profile.usePartnerAsEmergencyContact
        }

        if let state = sharedAppState {
            remindersEnabled = state.remindersEnabled

            var components = DateComponents()
            components.hour = state.reminderHour
            components.minute = state.reminderMinute
            reminderTime = Calendar.current.date(from: components) ?? reminderTime
        }

        if careTeamContacts.isEmpty {
            careTeamContacts = [.empty]
        }
    }

    private func saveProfileTapped() {
        if currentProfile == nil {
            showingAgreementPopup = true
        } else {
            saveProfile()
        }
    }

    private func saveProfile() {
        if let validationMessage = profileValidationMessage {
            saveErrorMessage = validationMessage
            return
        }

        let profile = currentProfile ?? UserProfile()
        if currentProfile == nil {
            modelContext.insert(profile)
        }

        profile.name = normalizedName
        profile.birthDate = includeBirthDate ? birthDate : nil
        profile.deliveryDate = includeDeliveryDate ? deliveryDate : nil
        profile.careTeam = normalizedCareTeamContacts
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
        profile.emergencyContactName = normalizedContactName(emergencyContactName)
        profile.emergencyContactPhone = normalizedPhone(emergencyContactPhone)
        profile.partnerContactName = normalizedContactName(partnerContactName)
        profile.partnerContactPhone = normalizedPhone(partnerContactPhone)
        profile.usePartnerAsEmergencyContact = usePartnerAsEmergencyContact

        let state = sharedAppState ?? AppState(id: AppState.sharedID)
        if sharedAppState == nil {
            modelContext.insert(state)
        }
        state.hasCompletedProfilePrompt = true
        state.remindersEnabled = remindersEnabled
        state.reminderHour = Calendar.current.component(.hour, from: reminderTime)
        state.reminderMinute = Calendar.current.component(.minute, from: reminderTime)
        if currentProfile == nil {
            state.hasAcceptedMedicalDisclaimer = true
            state.hasAcceptedPrivacyPolicy = true
            state.hasAcceptedLiabilityWaiver = true
        }

        do {
            try modelContext.save()
            showingAgreementPopup = false
            saveConfirmationMessage = remindersEnabled
                ? "Your profile was saved, and your daily reminder was updated."
                : "Your recovery and support contact information has been updated."
            saveConfirmation = true
            let reminderHour = state.reminderHour
            let reminderMinute = state.reminderMinute
            let areRemindersEnabled = state.remindersEnabled
            Task {
                do {
                    try await DailyReminderScheduler.sync(
                        enabled: areRemindersEnabled,
                        hour: reminderHour,
                        minute: reminderMinute
                    )
                } catch {
                    await MainActor.run {
                        saveErrorMessage = error.localizedDescription
                    }
                }
            }
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private var profileValidationMessage: String? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        if !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && normalizedName.count < 2 {
            return "Please enter at least a first name or a name with 2 or more characters."
        }

        if includeBirthDate && calendar.startOfDay(for: birthDate) > today {
            return "Birth date cannot be in the future."
        }

        if includeDeliveryDate && calendar.startOfDay(for: deliveryDate) > today {
            return "Delivery date cannot be in the future."
        }

        if includeBirthDate && includeDeliveryDate && birthDate > deliveryDate {
            return "Birth date should be on or before the delivery date."
        }

        for (index, contact) in careTeamContacts.enumerated() {
            if let validationMessage = careTeamValidationMessage(
                title: "Care Team Contact \(index + 1)",
                contact: contact
            ) {
                return validationMessage
            }
        }

        if !usePartnerAsEmergencyContact, let validationMessage = contactValidationMessage(title: "Emergency Contact", name: emergencyContactName, phone: emergencyContactPhone) {
            return validationMessage
        }

        if let validationMessage = contactValidationMessage(title: "Partner / Support Person", name: partnerContactName, phone: partnerContactPhone) {
            return validationMessage
        }

        return nil
    }

    private var normalizedName: String {
        normalizedContactName(name)
    }

    private var normalizedCareTeamContacts: [CareTeamContact] {
        careTeamContacts.compactMap { contact in
            let normalized = CareTeamContact(
                id: contact.id,
                name: normalizedContactName(contact.name),
                role: normalizedContactName(contact.role),
                phone: normalizedPhone(contact.phone),
                email: normalizedEmail(contact.email)
            )
            return normalized.hasAnyValue ? normalized : nil
        }
    }

    private func normalizedContactName(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    private func normalizedPhone(_ value: String) -> String {
        let digits = value.filter { $0.isNumber }

        guard !digits.isEmpty else { return "" }

        if digits.count == 10 {
            return "(\(digits.prefix(3))) \(digits.dropFirst(3).prefix(3))-\(digits.suffix(4))"
        }

        if digits.count == 11 && digits.first == "1" {
            let local = String(digits.dropFirst())
            return "+1 (\(local.prefix(3))) \(local.dropFirst(3).prefix(3))-\(local.suffix(4))"
        }

        return digits
    }

    private func normalizedEmail(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func contactValidationMessage(title: String, name: String, phone: String) -> String? {
        let trimmedName = normalizedContactName(name)
        let digits = phone.filter { $0.isNumber }

        if !trimmedName.isEmpty && digits.isEmpty {
            return "\(title) needs a phone number or should be left blank."
        }

        if trimmedName.isEmpty && !digits.isEmpty {
            return "\(title) needs a name to go with the phone number."
        }

        if !digits.isEmpty && digits.count < 10 {
            return "\(title) phone numbers should include at least 10 digits."
        }

        return nil
    }

    private func careTeamValidationMessage(title: String, contact: CareTeamContact) -> String? {
        let trimmedName = normalizedContactName(contact.name)
        let trimmedRole = normalizedContactName(contact.role)
        let digits = contact.phone.filter { $0.isNumber }
        let trimmedEmail = normalizedEmail(contact.email)

        if trimmedName.isEmpty && trimmedRole.isEmpty && digits.isEmpty && trimmedEmail.isEmpty {
            return nil
        }

        if trimmedName.isEmpty {
            return "\(title) needs a name."
        }

        if digits.isEmpty && trimmedEmail.isEmpty {
            return "\(title) needs a phone number or email."
        }

        if !digits.isEmpty && digits.count < 10 {
            return "\(title) phone numbers should include at least 10 digits."
        }

        if !trimmedEmail.isEmpty && !trimmedEmail.contains("@") {
            return "Enter a valid email for \(title.lowercased())."
        }

        return nil
    }

    private func addCareTeamContact() {
        careTeamContacts.append(.empty)
    }

    private func resetAllLocalData() {
        for item in dailyCheckIns {
            modelContext.delete(item)
        }

        for item in symptomEvents {
            modelContext.delete(item)
        }

        for item in alerts {
            modelContext.delete(item)
        }

        for item in profiles {
            modelContext.delete(item)
        }

        for item in appStates {
            modelContext.delete(item)
        }

        do {
            try modelContext.save()
            saveConfirmationMessage = "Local app data was deleted from this device."
            saveConfirmation = true

            Task {
                do {
                    try await DailyReminderScheduler.sync(enabled: false, hour: 9, minute: 0)
                } catch {
                    await MainActor.run {
                        saveErrorMessage = error.localizedDescription
                    }
                }
            }
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }
}

private struct ContactSectionCard: View {
    let title: String
    let subtitle: String
    @Binding var name: String
    @Binding var phone: String
    let icon: String
    let tint: Color
    var isDisabled: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(tint)
                    .frame(width: 46, height: 46)
                    .background(tint.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .appStyle(.sectionTitle)
                    Text(subtitle)
                        .appStyle(.supporting)
                }
            }

            TextField("Name", text: $name)
                .textFieldStyle(CalmTextInputStyle())
            TextField("Phone", text: $phone)
                .keyboardType(.phonePad)
                .textFieldStyle(CalmTextInputStyle())
        }
        .calmCard()
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.65 : 1)
    }
}

private struct CareTeamSectionCard: View {
    @Binding var contacts: [CareTeamContact]
    let onAddContact: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            FormSectionTitle(
                title: "Care Team",
                detail: "Add the people you may want to text, email, or reference from alerts and summaries."
            )

            ForEach($contacts) { $contact in
                let index = contacts.firstIndex(where: { $0.id == contact.id }) ?? 0
                CareTeamMemberFields(
                    title: "Care Team Contact \(index + 1)",
                    subtitle: index == 0
                        ? "Use this for the main person you would contact first."
                        : "Add anyone else you may want to reach quickly during recovery.",
                    contact: $contact,
                    tint: index == 0 ? AppTheme.primary : AppTheme.secondary,
                    onRemove: contacts.count > 1 ? {
                        contacts.removeAll { $0.id == contact.id }
                    } : nil
                )
            }

            Button("Add Another Care Team Contact", action: onAddContact)
                .buttonStyle(CalmSecondaryButtonStyle())
        }
        .calmCard()
    }
}

private struct CareTeamMemberFields: View {
    let title: String
    let subtitle: String
    @Binding var contact: CareTeamContact
    let tint: Color
    let onRemove: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .appStyle(.sectionTitle)
                    Text(subtitle)
                        .appStyle(.supporting)
                }

                Spacer()

                if let onRemove {
                    Button("Remove", action: onRemove)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.warning)
                }
            }

            TextField("Name", text: $contact.name)
                .textFieldStyle(CalmTextInputStyle())
            TextField("Role or title", text: $contact.role)
                .textFieldStyle(CalmTextInputStyle())
            TextField("Phone", text: $contact.phone)
                .keyboardType(.phonePad)
                .textFieldStyle(CalmTextInputStyle())
            TextField("Email", text: $contact.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(CalmTextInputStyle())
        }
        .padding(16)
        .background(tint.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        ProfileView()
    }
    .modelContainer(PersistenceController.inMemory())
}
