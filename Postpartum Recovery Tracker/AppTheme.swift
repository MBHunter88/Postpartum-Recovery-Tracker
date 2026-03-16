import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.95, green: 0.97, blue: 0.96)
    static let surface = Color(red: 0.99, green: 0.99, blue: 0.98)
    static let primary = Color(red: 0.19, green: 0.40, blue: 0.38)
    static let secondary = Color(red: 0.42, green: 0.54, blue: 0.52)
    static let accent = Color(red: 0.72, green: 0.84, blue: 0.78)
    static let highlight = Color(red: 0.89, green: 0.93, blue: 0.89)
    static let textPrimary = Color(red: 0.14, green: 0.22, blue: 0.21)
    static let textSecondary = Color(red: 0.34, green: 0.43, blue: 0.41)
    static let warning = Color(red: 0.70, green: 0.43, blue: 0.24)
}

enum AppTextStyle {
    case screenTitle
    case sectionTitle
    case body
    case bodyStrong
    case supporting
    case supportingStrong
    case metric
    case caption

    var font: Font {
        switch self {
        case .screenTitle:
            return .system(size: 30, weight: .bold, design: .rounded)
        case .sectionTitle:
            return .title3.weight(.semibold)
        case .body:
            return .body
        case .bodyStrong:
            return .body.weight(.semibold)
        case .supporting:
            return .subheadline
        case .supportingStrong:
            return .subheadline.weight(.semibold)
        case .metric:
            return .system(size: 48, weight: .bold, design: .rounded)
        case .caption:
            return .caption.weight(.medium)
        }
    }

    var color: Color {
        switch self {
        case .screenTitle, .sectionTitle, .body, .bodyStrong, .metric:
            return AppTheme.textPrimary
        case .supporting, .supportingStrong, .caption:
            return AppTheme.textSecondary
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .screenTitle:
            return 2
        case .supporting, .body, .bodyStrong:
            return 2
        default:
            return 0
        }
    }
}

extension Text {
    func appStyle(_ style: AppTextStyle, color: Color? = nil) -> some View {
        self
            .font(style.font)
            .foregroundStyle(color ?? style.color)
            .lineSpacing(style.lineSpacing)
    }
}

struct CalmCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(20)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppTheme.accent.opacity(0.55), lineWidth: 1)
            )
            .shadow(color: AppTheme.primary.opacity(0.08), radius: 18, x: 0, y: 10)
    }
}

extension View {
    func calmCard() -> some View {
        modifier(CalmCardModifier())
    }
}

struct ScreenHeader: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .appStyle(.screenTitle)
                Text(subtitle)
                    .appStyle(.supporting)
            }

            Spacer()

            Image(systemName: systemImage)
                .font(.system(size: 28))
                .foregroundStyle(AppTheme.primary)
                .frame(width: 56, height: 56)
                .background(AppTheme.highlight)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .accessibilityHidden(true)
        }
        .calmCard()
        .accessibilityElement(children: .combine)
    }
}

struct EmptyStateCard: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 28))
                .foregroundStyle(AppTheme.secondary)
                .accessibilityHidden(true)
            Text(title)
                .appStyle(.bodyStrong)
            Text(message)
                .appStyle(.supporting)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppTheme.accent.opacity(0.55), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

struct CalmPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.primary.opacity(configuration.isPressed ? 0.86 : 1))
            )
            .shadow(color: AppTheme.primary.opacity(configuration.isPressed ? 0.10 : 0.18), radius: 12, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

struct CalmSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(AppTheme.primary)
            .padding(.vertical, 16)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.highlight.opacity(configuration.isPressed ? 0.75 : 1))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.primary.opacity(0.16), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

struct FormSectionTitle: View {
    let title: String
    let detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .appStyle(.sectionTitle)
            if let detail {
                Text(detail)
                    .appStyle(.supporting)
            }
        }
    }
}

struct CalmTextInputStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .appTextFieldContainer()
    }
}

struct InputContainerModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.body)
            .foregroundStyle(AppTheme.textPrimary)
            .padding(14)
            .background(AppTheme.highlight)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.primary.opacity(0.08), lineWidth: 1)
            )
    }
}

struct ToggleCard<LabelContent: View>: View {
    @Binding var isOn: Bool
    @ViewBuilder let label: () -> LabelContent

    var body: some View {
        Toggle(isOn: $isOn) {
            label()
        }
        .padding(14)
        .background(AppTheme.highlight.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.primary.opacity(isOn ? 0.18 : 0.08), lineWidth: 1)
        )
        .tint(AppTheme.primary)
        .accessibilityElement(children: .combine)
    }
}

struct SelectionCard<Content: View>: View {
    let isSelected: Bool
    let tint: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(isSelected ? tint.opacity(0.14) : AppTheme.highlight.opacity(0.65))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? tint.opacity(0.40) : AppTheme.primary.opacity(0.06), lineWidth: 1)
            )
            .accessibilityElement(children: .combine)
    }
}

struct DailyCheckInSummaryCard: View {
    let entry: DailyCheckIn

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                .appStyle(.bodyStrong)

            HStack(spacing: 10) {
                MetricPill(label: "Pain", value: "\(entry.painScore)", systemImage: "bolt.heart.fill", tint: AppTheme.warning)
                MetricPill(label: "Mood", value: entry.mood.friendlyName, systemImage: "face.smiling.fill", tint: AppTheme.secondary)
                MetricPill(label: "Bleeding", value: entry.bleedingLevel.displayName, systemImage: "drop.fill", tint: AppTheme.primary)
            }

            if let notes = entry.notes, !notes.isEmpty {
                Text(notes)
                    .appStyle(.supporting)
                    .padding(.top, 2)
            }

            if let bloodPressureText = bloodPressureText {
                Text("Blood pressure: \(bloodPressureText)")
                    .appStyle(.caption, color: AppTheme.primary)
            }
        }
        .calmCard()
        .accessibilityElement(children: .combine)
    }

    private var bloodPressureText: String? {
        let systolic = entry.bloodPressureSystolic
        let diastolic = entry.bloodPressureDiastolic

        guard systolic != nil || diastolic != nil else { return nil }
        switch (systolic, diastolic) {
        case let (.some(sys), .some(dia)):
            return "\(sys) / \(dia)"
        case let (.some(sys), .none):
            return "\(sys) /"
        case let (.none, .some(dia)):
            return "/ \(dia)"
        case (.none, .none):
            return nil
        }
    }
}

struct MetricPill: View {
    let label: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: systemImage)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppTheme.highlight.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

extension View {
    func appTextFieldContainer() -> some View {
        modifier(InputContainerModifier())
    }
}
