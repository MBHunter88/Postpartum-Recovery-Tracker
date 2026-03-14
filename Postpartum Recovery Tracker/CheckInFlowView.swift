import SwiftUI
import SwiftData

struct CheckInFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var step: Int = 0

    @State private var pain: Int = 3
    @State private var bleeding: BleedingLevel = .light
    @State private var bleedingColor: BleedingColor = .brightRed
    @State private var mood: Mood = .okay
    @State private var phq2Q1: Bool = false
    @State private var phq2Q2: Bool = false
    @State private var temperature: String = ""
    @State private var notes: String = ""

    private let steps = ["Pain", "Bleeding Level", "Bleeding Color", "Mood", "Temperature", "Notes", "Review"]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(steps[step])
                .font(.title2).bold()
            Text("Step \(step + 1) of \(steps.count)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Group { currentStepView }
                .animation(.default, value: step)

            Spacer()

            HStack {
                if step > 0 {
                    Button("Back") { step -= 1 }
                }
                Spacer()
                if step < steps.count - 1 {
                    Button("Next") { step += 1 }
                        .buttonStyle(.borderedProminent)
                } else {
                    Button("Save Check-In", action: save)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding()
        .navigationTitle("Daily Check-In")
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
            StepTemperature(temperature: $temperature)
        case 5:
            StepNotes(notes: $notes)
        default:
            StepReview(pain: pain, bleeding: bleeding, bleedingColor: bleedingColor, mood: mood, phq2Q1: phq2Q1, phq2Q2: phq2Q2, temperature: temperature, notes: notes)
        }
    }

    private func save() {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        let tempValue: Double? = Double(temperature.trimmingCharacters(in: .whitespaces))
        let descriptor = FetchDescriptor<DailyCheckIn>(
            predicate: #Predicate { $0.date == startOfToday }
        )

        let entry: DailyCheckIn
        if let existingEntry = try? modelContext.fetch(descriptor).first {
            existingEntry.painScore = pain
            existingEntry.bleedingLevelRaw = bleeding
            existingEntry.bleedingColorRaw = bleedingColor
            existingEntry.moodRaw = mood
            existingEntry.phq2Q1 = phq2Q1
            existingEntry.phq2Q2 = phq2Q2
            existingEntry.temperatureF = tempValue
            existingEntry.notes = notes.isEmpty ? nil : notes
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
                notes: notes.isEmpty ? nil : notes,
                consentGiven: true,
                isLocalOnly: true
            )
            modelContext.insert(entry)
        }

        RuleEngine.evaluateNewCheckIn(entry, in: modelContext)
        dismiss()
    }
}

// MARK: - Step Subviews

private struct StepPain: View {
    @Binding var pain: Int
    var body: some View {
        Stepper(value: $pain, in: 0...10) {
            Text("Pain Scale: \(pain)")
        }
    }
}

private struct StepBleedingLevel: View {
    @Binding var bleeding: BleedingLevel
    var body: some View {
        Picker("Level", selection: $bleeding) {
            ForEach(BleedingLevel.allCases, id: \.self) { level in
                Text(level.displayName).tag(level)
            }
        }
        .pickerStyle(.segmented)
    }
}

private struct StepBleedingColor: View {
    @Binding var bleedingColor: BleedingColor
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Color", selection: $bleedingColor) {
                ForEach(BleedingColor.allCases, id: \.self) { c in
                    Text(c.friendlyName).tag(c)
                }
            }
            .pickerStyle(.segmented)
            Text(bleedingColor.guidance)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

private struct StepMood: View {
    @Binding var mood: Mood
    @Binding var phq2Q1: Bool
    @Binding var phq2Q2: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Mood", selection: $mood) {
                ForEach(Mood.allCases, id: \.self) { m in
                    Text(m.friendlyName).tag(m)
                }
            }
            .pickerStyle(.segmented)
            Toggle("Little interest/pleasure", isOn: $phq2Q1)
            Toggle("Feeling down/depressed", isOn: $phq2Q2)
        }
    }
}

private struct StepTemperature: View {
    @Binding var temperature: String
    var body: some View {
        TextField("Temperature (°F) — optional", text: $temperature)
            .keyboardType(.decimalPad)
            .textFieldStyle(.roundedBorder)
    }
}

private struct StepNotes: View {
    @Binding var notes: String
    var body: some View {
        TextField("Anything else?", text: $notes, axis: .vertical)
            .textFieldStyle(.roundedBorder)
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
    let notes: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Review")
                .font(.headline)
            Text("Pain: \(pain)")
            Text("Bleeding: \(bleeding.displayName)")
            Text("Color: \(bleedingColor.friendlyName)")
            Text("Mood: \(mood.friendlyName)")
            if phq2Q1 || phq2Q2 {
                Text("PHQ-2 positive")
            }
            if !temperature.isEmpty {
                Text("Temp: \(temperature)°F")
            }
            if !notes.isEmpty {
                Text("Notes: \(notes)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        CheckInFlowView()
    }
}
