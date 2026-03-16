import SwiftUI
import SwiftData

struct CheckInFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]

    @State private var step: Int = 0

    @State private var pain: Int = 3
    @State private var bleeding: BleedingLevel = .light
    @State private var bleedingColor: BleedingColor = .brightRed
    @State private var mood: Mood = .okay
    @State private var phq2Q1: Bool = false
    @State private var phq2Q2: Bool = false
    @State private var temperature: String = ""
    @State private var bloodPressureSystolic = ""
    @State private var bloodPressureDiastolic = ""
    @State private var notes: String = ""
    @State private var evaluatedAlerts: [EvaluatedAlert] = []
    @State private var showingAlertSummary = false
    @State private var saveErrorMessage: String?

    private let steps = ["Pain", "Bleeding Level", "Bleeding Color", "Mood", "Temperature", "Notes", "Review"]
    private let stepIcons = ["figure.walk", "drop.fill", "drop.circle.fill", "face.smiling", "thermometer.medium", "square.and.pencil", "checkmark.circle.fill"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(steps[step])
                                .appStyle(.screenTitle)
                            Text(stepDescription)
                                .appStyle(.supporting)
                        }

                        Spacer()

                        Image(systemName: stepIcons[step])
                            .font(.system(size: 30))
                            .foregroundStyle(AppTheme.primary)
                            .frame(width: 58, height: 58)
                            .background(AppTheme.highlight)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .accessibilityHidden(true)
                    }

                    ProgressView(value: Double(step + 1), total: Double(steps.count))
                        .tint(AppTheme.primary)

                    Text("Step \(step + 1) of \(steps.count)")
                        .appStyle(.caption)
                }
                .calmCard()

                VStack(alignment: .leading, spacing: 16) {
                    Group { currentStepView }
                        .animation(.easeInOut(duration: 0.2), value: step)
                }
                .calmCard()

                HStack(spacing: 12) {
                    if step > 0 {
                        Button("Back") { step -= 1 }
                            .buttonStyle(CalmSecondaryButtonStyle())
                            .accessibilityIdentifier("checkin.backButton")
                    }
                    if step < steps.count - 1 {
                        Button("Next") { step += 1 }
                            .buttonStyle(CalmPrimaryButtonStyle())
                            .accessibilityIdentifier("checkin.nextButton")
                    } else {
                        Button("Save Check-In", action: save)
                            .buttonStyle(CalmPrimaryButtonStyle())
                            .accessibilityIdentifier("checkin.saveButton")
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Daily Check-In")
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
        .alert("Unable to save check-in", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    @ViewBuilder
    private var currentStepView: some View {
        switch step {
        case 0:
            StepPain(pain: $pain)
        case 1:
            StepBleedingLevel(bleeding: $bleeding)
        case 2:
            StepBleedingColor(bleedingColor: $bleedingColor)
        case 3:
            StepMood(mood: $mood, phq2Q1: $phq2Q1, phq2Q2: $phq2Q2)
        case 4:
            StepTemperature(
                temperature: $temperature,
                bloodPressureSystolic: $bloodPressureSystolic,
                bloodPressureDiastolic: $bloodPressureDiastolic
            )
        case 5:
            StepNotes(notes: $notes)
        default:
            StepReview(
                pain: pain,
                bleeding: bleeding,
                bleedingColor: bleedingColor,
                mood: mood,
                phq2Q1: phq2Q1,
                phq2Q2: phq2Q2,
                temperature: temperature,
                bloodPressureSystolic: bloodPressureSystolic,
                bloodPressureDiastolic: bloodPressureDiastolic,
                notes: notes
            )
        }
    }

    private func save() {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        let trimmedTemperature = temperature.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSystolic = bloodPressureSystolic.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDiastolic = bloodPressureDiastolic.trimmingCharacters(in: .whitespacesAndNewlines)

        let tempValue: Double?
        if trimmedTemperature.isEmpty {
            tempValue = nil
        } else if let parsedTemperature = Double(trimmedTemperature) {
            guard (90...110).contains(parsedTemperature) else {
                saveErrorMessage = "Enter a temperature between 90°F and 110°F, or leave it blank."
                return
            }
            tempValue = parsedTemperature
        } else {
            saveErrorMessage = "Enter temperature using numbers only, like 100.4."
            return
        }

        if trimmedSystolic.isEmpty != trimmedDiastolic.isEmpty {
            saveErrorMessage = "Enter both blood pressure numbers, or leave both blank."
            return
        }

        let systolicValue: Int?
        if trimmedSystolic.isEmpty {
            systolicValue = nil
        } else if let parsedSystolic = Int(trimmedSystolic), (40...250).contains(parsedSystolic) {
            systolicValue = parsedSystolic
        } else {
            saveErrorMessage = "Enter a valid systolic blood pressure."
            return
        }

        let diastolicValue: Int?
        if trimmedDiastolic.isEmpty {
            diastolicValue = nil
        } else if let parsedDiastolic = Int(trimmedDiastolic), (30...180).contains(parsedDiastolic) {
            diastolicValue = parsedDiastolic
        } else {
            saveErrorMessage = "Enter a valid diastolic blood pressure."
            return
        }
        let descriptor = FetchDescriptor<DailyCheckIn>(
            predicate: #Predicate { $0.date == startOfToday }
        )
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let entry: DailyCheckIn
        if let existingEntry = try? modelContext.fetch(descriptor).first {
            existingEntry.painScore = pain
            existingEntry.lochiaColorRaw = bleedingColor.legacyLochiaColor
            existingEntry.moodScore = mood.legacyMoodScore
            existingEntry.bleedingLevelRaw = bleeding
            existingEntry.bleedingColorRaw = bleedingColor
            existingEntry.moodRaw = mood
            existingEntry.phq2Q1 = phq2Q1
            existingEntry.phq2Q2 = phq2Q2
            existingEntry.temperatureF = tempValue
            existingEntry.bloodPressureSystolic = systolicValue
            existingEntry.bloodPressureDiastolic = diastolicValue
            existingEntry.notes = trimmedNotes.isEmpty ? nil : trimmedNotes
            existingEntry.consentGiven = true
            existingEntry.isLocalOnly = true
            entry = existingEntry
        } else {
            entry = DailyCheckIn(
                date: startOfToday,
                painScore: pain,
                bleedingLevel: bleeding,
                bleedingColor: bleedingColor,
                mood: mood,
                phq2Q1: phq2Q1,
                phq2Q2: phq2Q2,
                temperatureF: tempValue,
                bloodPressureSystolic: systolicValue,
                bloodPressureDiastolic: diastolicValue,
                notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
                consentGiven: true,
                isLocalOnly: true
            )
            modelContext.insert(entry)
        }

        evaluatedAlerts = RuleEngine.evaluateNewCheckIn(entry, in: modelContext)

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

    private var profile: UserProfile? {
        profiles.first
    }

    private var saveErrorPresented: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }

    private func notifyCareProvider() {
        ContactActionRouter.openTextMessage(to: profile?.preferredCareTeamContact.phone)
    }

    private var stepDescription: String {
        switch step {
        case 0:
            return "How is your pain today?"
        case 1:
            return "How would you describe your bleeding today?"
        case 2:
            return "If you'd like, you can also note the color."
        case 3:
            return "How are you feeling today?"
        case 4:
            return "Optional: add your temperature and blood pressure if you checked them."
        case 5:
            return "Anything else you'd like to note today?"
        default:
            return "Everything look right before saving?"
        }
    }
}

struct PostSaveAlertSheet: View {
    let alerts: [EvaluatedAlert]
    let providerName: String?
    let providerPhone: String?
    let onNotifyCareProvider: () -> Void
    let onDone: () -> Void

    private var hasHighPriorityAlert: Bool {
        alerts.contains { $0.shouldOfferProviderContact }
    }

    private var hasProviderContact: Bool {
        let name = providerName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let phone = providerPhone?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return !name.isEmpty || !phone.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(hasHighPriorityAlert ? "Check in with your care team" : "Check-in saved")
                            .appStyle(.screenTitle)
                        Text(summaryText)
                            .appStyle(.supporting)
                    }
                    .calmCard()

                    VStack(spacing: 12) {
                        ForEach(alerts) { alert in
                            EvaluatedAlertCard(alert: alert)
                        }
                    }

                    if hasHighPriorityAlert {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Care Team")
                                .appStyle(.sectionTitle)
                            Text(providerSupportText)
                                .appStyle(.supporting)

                            if hasProviderContact {
                                Button("Notify Care Team", action: onNotifyCareProvider)
                                    .buttonStyle(CalmPrimaryButtonStyle())
                            } else {
                                Text("Add a care team contact in Profile to turn this into a quick contact action.")
                                    .appStyle(.caption, color: AppTheme.warning)
                                    .padding(.top, 4)
                            }
                        }
                        .calmCard()
                    }

                    Button("Done", action: onDone)
                        .buttonStyle(CalmSecondaryButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var summaryText: String {
        hasHighPriorityAlert
            ? LocalizedCopy.CheckIn.urgentSummary
            : LocalizedCopy.CheckIn.attentionSummary
    }

    private var providerSupportText: String {
        let storedName = providerName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return storedName.isEmpty
            ? LocalizedCopy.CheckIn.providerShortcutMissing
            : LocalizedCopy.CheckIn.providerShortcut(named: storedName)
    }
}

private struct EvaluatedAlertCard: View {
    let alert: EvaluatedAlert

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: iconName)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 44, height: 44)
                .background(iconColor.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(alert.reason)
                        .appStyle(.bodyStrong)
                    Spacer()
                    PostSaveLevelBadge(level: alert.level)
                }

                Text(detailText)
                    .appStyle(.supporting)
            }
        }
        .calmCard()
    }

    private var detailText: String {
        switch alert.level {
        case .info:
            return "Noted for awareness."
        case .attention:
            return "This is worth watching closely and sharing with your care team."
        case .urgent:
            return LocalizedCopy.CheckIn.urgentAlertDetail
        }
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
        case .urgent: return .red
        }
    }
}

private struct PostSaveLevelBadge: View {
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
        switch level {
        case .info: return "Info"
        case .attention: return "Attention"
        case .urgent: return "Urgent"
        }
    }

    private var color: Color {
        switch level {
        case .info: return .blue
        case .attention: return .orange
        case .urgent: return .red
        }
    }
}

// MARK: - Step Subviews

private struct StepPain: View {
    @Binding var pain: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            FormSectionTitle(
                title: "Pain Scale",
                detail: "Choose the level that feels closest right now."
            )

            HStack(alignment: .firstTextBaseline) {
                Text("\(pain)")
                    .appStyle(.metric, color: AppTheme.primary)
                Text("out of 10")
                    .appStyle(.bodyStrong, color: AppTheme.textSecondary)
            }

            Slider(value: Binding(get: { Double(pain) }, set: { pain = Int($0.rounded()) }), in: 0...10, step: 1)
                .tint(AppTheme.primary)
                .accessibilityIdentifier("checkin.painSlider")
                .accessibilityLabel("Pain scale")
                .accessibilityValue("\(pain) out of 10")

            HStack {
                Text("Low")
                Spacer()
                Text("High")
            }
            .foregroundStyle(AppTheme.textSecondary)
            .font(AppTextStyle.caption.font)
        }
    }
}

private struct StepBleedingLevel: View {
    @Binding var bleeding: BleedingLevel
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionTitle(
                title: "Bleeding Level",
                detail: "Choose what feels closest to today’s bleeding."
            )
            Picker("Level", selection: $bleeding) {
                ForEach(BleedingLevel.allCases, id: \.self) { level in
                    Text(level.displayName).tag(level)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("checkin.bleedingLevelPicker")
            .accessibilityHint("Choose the bleeding level for today")
        }
    }
}

private struct StepBleedingColor: View {
    @Binding var bleedingColor: BleedingColor
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionTitle(
                title: "Bleeding Color",
                detail: bleedingColor.guidance
            )
            Picker("Color", selection: $bleedingColor) {
                ForEach(BleedingColor.allCases, id: \.self) { c in
                    Text(c.friendlyName).tag(c)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("checkin.bleedingColorPicker")
            .accessibilityHint("Choose the bleeding color for today")
        }
    }
}

private struct StepMood: View {
    @Binding var mood: Mood
    @Binding var phq2Q1: Bool
    @Binding var phq2Q2: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionTitle(
                title: "Mood",
                detail: "Choose the description that feels closest right now. It does not need to be perfect."
            )

            VStack(spacing: 12) {
                ForEach(Mood.allCases, id: \.self) { option in
                    Button {
                        mood = option
                    } label: {
                        SelectionCard(isSelected: mood == option, tint: AppTheme.secondary) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(option.friendlyName)
                                    .appStyle(.bodyStrong)
                                Text(option.supportText)
                                    .appStyle(.supporting)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("checkin.mood.\(option.rawValue)")
                }
            }
            .padding(.bottom, 6)

            VStack(spacing: 12) {
                MoodToggleRow(title: "Little interest or pleasure", isOn: $phq2Q1)
                MoodToggleRow(title: "Feeling down or depressed", isOn: $phq2Q2)
            }
        }
    }
}

private struct StepTemperature: View {
    @Binding var temperature: String
    @Binding var bloodPressureSystolic: String
    @Binding var bloodPressureDiastolic: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionTitle(
                title: "Temperature and Blood Pressure",
                detail: "Leave blank for anything you did not check today."
            )

            TextField("Temperature (°F) optional", text: $temperature)
                .keyboardType(.decimalPad)
                .textFieldStyle(CalmTextInputStyle())
                .accessibilityIdentifier("checkin.temperatureField")
                .accessibilityLabel("Temperature in degrees Fahrenheit")

            HStack(spacing: 12) {
                TextField("Systolic", text: $bloodPressureSystolic)
                    .keyboardType(.numberPad)
                    .textFieldStyle(CalmTextInputStyle())
                    .accessibilityIdentifier("checkin.systolicField")
                    .accessibilityLabel("Systolic blood pressure")

                TextField("Diastolic", text: $bloodPressureDiastolic)
                    .keyboardType(.numberPad)
                    .textFieldStyle(CalmTextInputStyle())
                    .accessibilityIdentifier("checkin.diastolicField")
                    .accessibilityLabel("Diastolic blood pressure")
            }

            Text("Blood pressure example: 120 / 80")
                .appStyle(.caption)
        }
    }
}

private struct StepNotes: View {
    @Binding var notes: String
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FormSectionTitle(
                title: "Notes",
                detail: "Short notes can be especially helpful for care-team updates."
            )
            TextField("Anything else you want to remember?", text: $notes, axis: .vertical)
                .lineLimit(4, reservesSpace: true)
                .textFieldStyle(CalmTextInputStyle())
                .accessibilityIdentifier("checkin.notesField")
        }
    }
}

private struct StepReview: View {
    let pain: Int
    let bleeding: BleedingLevel
    let bleedingColor: BleedingColor
    let mood: Mood
    let phq2Q1: Bool
    let phq2Q2: Bool
    let temperature: String
    let bloodPressureSystolic: String
    let bloodPressureDiastolic: String
    let notes: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Review")
                .appStyle(.sectionTitle)
            ReviewRow(label: "Pain", value: "\(pain) / 10")
            ReviewRow(label: "Bleeding", value: bleeding.displayName)
            ReviewRow(label: "Color", value: bleedingColor.friendlyName)
            ReviewRow(label: "Mood", value: mood.friendlyName)
            if phq2Q1 || phq2Q2 {
                ReviewRow(label: "Mood screen", value: "Follow-up may be helpful")
            }
            if !temperature.isEmpty {
                ReviewRow(label: "Temp", value: "\(temperature)°F")
            }
            if !bloodPressureDisplay.isEmpty {
                ReviewRow(label: "Blood pressure", value: bloodPressureDisplay)
            }
            if !notes.isEmpty {
                ReviewRow(label: "Notes", value: notes)
            }
        }
    }

    private var bloodPressureDisplay: String {
        let systolic = bloodPressureSystolic.trimmingCharacters(in: .whitespaces)
        let diastolic = bloodPressureDiastolic.trimmingCharacters(in: .whitespaces)

        guard !systolic.isEmpty || !diastolic.isEmpty else { return "" }
        if systolic.isEmpty { return "/ \(diastolic)" }
        if diastolic.isEmpty { return "\(systolic) /" }
        return "\(systolic) / \(diastolic)"
    }
}

#Preview {
    NavigationStack {
        CheckInFlowView()
    }
}

private struct MoodToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        ToggleCard(isOn: $isOn) {
            Text(title)
                .appStyle(.body)
        }
    }
}

private struct ReviewRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .appStyle(.caption)
            Text(value)
                .appStyle(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppTheme.highlight.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
