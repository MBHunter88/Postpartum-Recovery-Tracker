import SwiftUI
import SwiftData

struct SymptomLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]

    @State private var selectedType: SymptomType = .heavyBleeding
    @State private var notes = ""
    @State private var evaluatedAlerts: [EvaluatedAlert] = []
    @State private var showingAlertSummary = false
    @State private var saveErrorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Log A Symptom",
                    subtitle: "Use this for symptoms you want to note right away, especially if something changes before your next check-in.",
                    systemImage: "cross.case.circle.fill"
                )

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "What are you noticing?",
                        detail: "Choose the symptom that feels closest. You can add details below."
                    )

                    VStack(spacing: 12) {
                        ForEach(selectableSymptoms, id: \.self) { symptom in
                            Button {
                                selectedType = symptom
                            } label: {
                                SelectionCard(isSelected: selectedType == symptom, tint: selectedTint(for: symptom)) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(title(for: symptom))
                                            .appStyle(.bodyStrong)
                                        Text(detail(for: symptom))
                                            .appStyle(.supporting)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("symptom.\(symptom.rawValue)")
                        }
                    }
                }
                .calmCard()

                VStack(alignment: .leading, spacing: 12) {
                    FormSectionTitle(
                        title: "Notes",
                        detail: "Optional details can help you remember what changed or what happened first."
                    )

                    TextField("Add any details you want to remember", text: $notes, axis: .vertical)
                        .lineLimit(4, reservesSpace: true)
                        .textFieldStyle(CalmTextInputStyle())
                        .accessibilityIdentifier("symptom.notesField")
                }
                .calmCard()

                if selectedType != .other {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Care Note")
                            .appStyle(.sectionTitle)
                        Text(careNoteText)
                            .appStyle(.supporting)
                    }
                    .calmCard()
                }

                Button("Save Symptom", action: saveSymptom)
                    .buttonStyle(CalmPrimaryButtonStyle())
                    .accessibilityIdentifier("symptom.saveButton")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Symptom Log")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAlertSummary) {
            PostSaveAlertSheet(
                alerts: evaluatedAlerts,
                providerName: profile?.preferredCareTeamContact.name,
                providerPhone: profile?.preferredCareTeamContact.phone,
                onNotifyCareProvider: { notifyCareProvider() },
                onDone: { dismiss() }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .alert("Unable to save symptom", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    private var selectableSymptoms: [SymptomType] {
        SymptomType.allCases
    }

    private var profile: UserProfile? {
        profiles.first
    }

    private var saveErrorPresented: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }

    private var careNoteText: String {
        switch selectedType {
        case .chestPain, .shortnessOfBreath:
            return LocalizedCopy.Symptoms.chestPain
        case .heavyBleeding:
            return LocalizedCopy.Symptoms.heavyBleeding
        case .severeHeadache:
            return LocalizedCopy.Symptoms.severeHeadache
        case .legPainSwelling:
            return LocalizedCopy.Symptoms.legPainSwelling
        case .fever:
            return LocalizedCopy.Symptoms.fever
        case .other:
            return ""
        }
    }

    private func saveSymptom() {
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let event = SymptomEvent(
            timestamp: Date(),
            type: selectedType,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
            isSensitive: selectedType != .other
        )

        modelContext.insert(event)
        evaluatedAlerts = RuleEngine.evaluateNewSymptom(event, in: modelContext)

        do {
            try modelContext.save()
        } catch {
            saveErrorMessage = error.localizedDescription
            return
        }

        if evaluatedAlerts.isEmpty {
            dismiss()
        } else {
            showingAlertSummary = true
        }
    }

    private func notifyCareProvider() {
        ContactActionRouter.openTextMessage(to: profile?.preferredCareTeamContact.phone)
    }

    private func title(for symptom: SymptomType) -> String {
        switch symptom {
        case .chestPain: return "Chest pain"
        case .shortnessOfBreath: return "Trouble breathing"
        case .heavyBleeding: return "Heavy bleeding"
        case .severeHeadache: return "Severe headache"
        case .legPainSwelling: return "One-sided leg pain or swelling"
        case .fever: return "Fever or chills"
        case .other: return "Something else"
        }
    }

    private func detail(for symptom: SymptomType) -> String {
        switch symptom {
        case .chestPain: return "A sudden, tight, sharp, or pressure-like pain in your chest."
        case .shortnessOfBreath: return "Feeling like you cannot catch your breath or are breathing harder than usual."
        case .heavyBleeding: return "Bleeding that feels much heavier, soaks pads quickly, or includes large clots."
        case .severeHeadache: return "A headache that feels intense, unusual, or hard to shake."
        case .legPainSwelling: return "Pain, warmth, or swelling that is stronger on one side."
        case .fever: return "A measured fever or feeling feverish with chills."
        case .other: return "A symptom you want to note even if it is not listed above."
        }
    }

    private func selectedTint(for symptom: SymptomType) -> Color {
        switch symptom {
        case .other:
            return AppTheme.secondary
        case .severeHeadache:
            return AppTheme.warning
        default:
            return .red
        }
    }
}

#Preview {
    NavigationStack {
        SymptomLogView()
    }
    .modelContainer(PersistenceController.inMemory())
}
