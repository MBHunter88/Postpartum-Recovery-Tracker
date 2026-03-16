import SwiftUI

struct ResourcesView: View {
    private let lochiaStages: [LochiaStage] = [
        LochiaStage(
            title: "Lochia rubra",
            timeframe: "Days 1-4",
            color: Color(red: 0.73, green: 0.30, blue: 0.26),
            description: "Bright or dark red bleeding is common early on. Small clots can happen, but soaking pads quickly is not expected."
        ),
        LochiaStage(
            title: "Lochia serosa",
            timeframe: "Days 4-10",
            color: Color(red: 0.78, green: 0.56, blue: 0.46),
            description: "Flow often lightens to pink or brown as the uterus keeps healing."
        ),
        LochiaStage(
            title: "Lochia alba",
            timeframe: "Day 10 and later",
            color: Color(red: 0.86, green: 0.84, blue: 0.64),
            description: "Cream, yellow, or white discharge can continue while recovery winds down."
        )
    ]

    private let commonSymptoms: [ResourceFact] = [
        ResourceFact(title: "Cramping", detail: "Afterpains are common, especially while breastfeeding, and usually improve over the first week."),
        ResourceFact(title: "Breast changes", detail: "Fullness, leaking, and tenderness can happen as milk comes in."),
        ResourceFact(title: "Fatigue", detail: "Recovery, interrupted sleep, and feeding routines can all make rest harder."),
        ResourceFact(title: "Mood shifts", detail: "Tearfulness and emotional ups and downs can show up in the first two weeks.")
    ]

    private let warningSigns: [ResourceFact] = [
        ResourceFact(title: "Heavy bleeding", detail: "Soaking a pad in an hour, passing large clots, or bleeding that suddenly gets heavier needs prompt attention."),
        ResourceFact(title: "Fever or chills", detail: "A temperature of 100.4°F or higher can be a sign of infection."),
        ResourceFact(title: "Chest pain or trouble breathing", detail: LocalizedCopy.Resources.chestPain),
        ResourceFact(title: "One-sided leg pain or swelling", detail: LocalizedCopy.Resources.legPainSwelling),
        ResourceFact(title: "Severe headache or vision changes", detail: LocalizedCopy.Resources.severeHeadache),
        ResourceFact(title: "Feeling unsafe emotionally", detail: LocalizedCopy.Resources.emotionalEmergency)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ScreenHeader(
                    title: "Resources",
                    subtitle: "Quick visual guides for normal recovery patterns and warning signs.",
                    systemImage: "book.pages.fill"
                )

                VStack(alignment: .leading, spacing: 16) {
                    FormSectionTitle(
                        title: "Lochia Guide",
                        detail: "Bleeding often changes color and amount as healing progresses."
                    )

                    VStack(spacing: 12) {
                        ForEach(lochiaStages) { stage in
                            LochiaStageCard(stage: stage)
                        }
                    }
                }
                .calmCard()

                ResourceSectionCard(
                    title: "Common Symptoms",
                    subtitle: "These can happen during a normal recovery, though they should still be discussed if they feel intense or are getting worse.",
                    facts: commonSymptoms,
                    icon: "heart.text.square.fill",
                    tint: AppTheme.secondary
                )

                ResourceSectionCard(
                    title: "Warning Signs",
                    subtitle: LocalizedCopy.Resources.warningSignsSubtitle,
                    facts: warningSigns,
                    icon: "cross.case.circle.fill",
                    tint: .red
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ResourceSectionCard: View {
    let title: String
    let subtitle: String
    let facts: [ResourceFact]
    let icon: String
    let tint: Color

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

            VStack(spacing: 12) {
                ForEach(facts) { fact in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(fact.title)
                            .appStyle(.bodyStrong)
                        Text(fact.detail)
                            .appStyle(.supporting)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(AppTheme.highlight.opacity(0.72))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
        .calmCard()
    }
}

private struct LochiaStageCard: View {
    let stage: LochiaStage

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [stage.color, stage.color.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 72, height: 92)
                .overlay(
                    Image(systemName: "drop.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.white.opacity(0.88))
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(stage.title)
                    .appStyle(.bodyStrong)
                Text(stage.timeframe)
                    .appStyle(.caption, color: AppTheme.primary)
                Text(stage.description)
                    .appStyle(.supporting)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppTheme.highlight.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct LochiaStage: Identifiable {
    let id = UUID()
    let title: String
    let timeframe: String
    let color: Color
    let description: String
}

private struct ResourceFact: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
}

#Preview {
    NavigationStack {
        ResourcesView()
    }
}
