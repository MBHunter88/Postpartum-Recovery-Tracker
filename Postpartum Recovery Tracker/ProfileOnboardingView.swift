import SwiftUI
import SwiftData

struct ProfileOnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var appStates: [AppState]
    @Query private var profiles: [UserProfile]

    @State private var name = ""
    @State private var includeDeliveryDate = true
    @State private var deliveryDate = Date()
    @State private var saveErrorMessage: String?
    @State private var showingAgreementPopup = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 42))
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 72, height: 72)
                        .background(AppTheme.highlight)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .accessibilityHidden(true)

                    Text("Set up your profile")
                        .appStyle(.screenTitle)

                    Text("Add your name and recovery timing now, or skip and fill in the rest later from the profile icon.")
                        .appStyle(.supporting)
                }
                .calmCard()

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "Getting Started",
                        detail: "A profile helps personalize check-ins, summaries, and provider support."
                    )

                    TextField("Your name", text: $name)
                        .textFieldStyle(CalmTextInputStyle())

                    Toggle("Add delivery date", isOn: $includeDeliveryDate)
                        .tint(AppTheme.primary)

                    if includeDeliveryDate {
                        DatePicker("Delivery date", selection: $deliveryDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                    }
                }
                .calmCard()

                VStack(spacing: 12) {
                    Button("Create Profile", action: beginProfileCreation)
                        .buttonStyle(CalmPrimaryButtonStyle())
                        .disabled(trimmedName.isEmpty)

                    Button("Maybe Later", action: skipForNow)
                        .buttonStyle(CalmSecondaryButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .alert("Unable to continue", isPresented: saveErrorPresented) {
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
                onAgree: createProfile,
                onCancel: { showingAgreementPopup = false }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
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

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func beginProfileCreation() {
        showingAgreementPopup = true
    }

    private func createProfile() {
        if Calendar.current.startOfDay(for: deliveryDate) > Calendar.current.startOfDay(for: Date()) {
            saveErrorMessage = "Delivery date cannot be in the future."
            return
        }

        let profile = profiles.first ?? UserProfile()
        if profiles.first == nil {
            modelContext.insert(profile)
        }

        profile.name = trimmedName
        profile.deliveryDate = includeDeliveryDate ? deliveryDate : nil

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
            showingAgreementPopup = false
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func skipForNow() {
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
}

#Preview {
    ProfileOnboardingView()
        .modelContainer(PersistenceController.inMemory())
}
