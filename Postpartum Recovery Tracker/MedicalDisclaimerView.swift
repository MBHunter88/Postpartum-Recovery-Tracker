import SwiftUI
import SwiftData

struct MedicalDisclaimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var appStates: [AppState]
    @State private var isLocalOnly: Bool = true
    @State private var saveErrorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Important Information")
                .font(.title)
                .bold()

            Text("This app is not a medical device and does not provide medical advice. If you experience heavy bleeding, chest pain, shortness of breath, severe headache, fever, or any concerning symptoms, contact your healthcare provider or emergency services.")

            Toggle("Store my data only on this device", isOn: $isLocalOnly)
                .accessibilityHint("Keep data private to this device")

            Button(action: accept) {
                Text("I Understand")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .onAppear {
            if let state = sharedAppState {
                isLocalOnly = state.isLocalOnlyStorage
            }
        }
        .alert("Unable to Save Preferences", isPresented: saveErrorPresented) {
            Button("OK", role: .cancel) {
                saveErrorMessage = nil
            }
        } message: {
            Text(saveErrorMessage ?? "Please try again.")
        }
    }

    private func accept() {
        if let state = sharedAppState {
            state.hasAcceptedMedicalDisclaimer = true
            state.isLocalOnlyStorage = isLocalOnly
        } else {
            let state = AppState(
                id: AppState.sharedID,
                hasAcceptedMedicalDisclaimer: true,
                isLocalOnlyStorage: isLocalOnly
            )
            modelContext.insert(state)
        }
        do {
            try modelContext.save()
        } catch {
            saveErrorMessage = error.localizedDescription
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
}

#Preview {
    let container = try! ModelContainer(for: AppState.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return MedicalDisclaimerView()
        .modelContainer(container)
}
