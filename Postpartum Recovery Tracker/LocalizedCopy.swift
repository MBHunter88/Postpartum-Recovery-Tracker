import Foundation

enum LocalizedCopy {
    enum Agreement {
        static let subtitle = String(
            localized: "agreement.subtitle",
            defaultValue: "Please review how this app works, how information is stored, and what it cannot do before continuing.",
            comment: "Subtitle shown on agreement and disclaimer screens"
        )
        static let medicalDisclaimer = String(
            localized: "agreement.medical_disclaimer",
            defaultValue: "This app is a symptom-tracking and recovery support tool only. It does not provide medical advice, diagnosis, treatment, clinical monitoring, or emergency response. Use it to organize information, not to decide whether care is needed. If symptoms feel severe, sudden, hard to explain, or are getting worse, contact a qualified clinician promptly or call 911 right away.",
            comment: "Medical disclaimer shown before using the app"
        )
        static let privacyPolicy = String(
            localized: "agreement.privacy_policy",
            defaultValue: "In this version, your profile, check-ins, symptom logs, alerts, and reminder preferences are stored locally on this device. The app does not automatically send information to clinicians, family, emergency contacts, or the developer. Sharing only happens when you intentionally use a share, text, email, or phone action.",
            comment: "Privacy policy summary shown before using the app"
        )
        static let liabilityWaiver = String(
            localized: "agreement.liability_waiver",
            defaultValue: "By continuing, you understand that using this app is optional and does not create a clinician-patient relationship, supervision, or emergency coverage. You remain responsible for seeking medical care, following professional guidance, and using emergency services when needed. App content may not reflect every postpartum condition or every individual situation.",
            comment: "Liability waiver summary shown before using the app"
        )
        static let localOnlyNotice = String(
            localized: "agreement.local_only_notice",
            defaultValue: "This version stores recovery information locally on this device only. There is no cloud sync, automatic clinician review, or background sharing.",
            comment: "Callout describing local-only data behavior"
        )
    }

    enum Privacy {
        static let screenSubtitle = String(
            localized: "privacy.screen_subtitle",
            defaultValue: "A clear summary of how this app stores information, what sharing means, and how to remove local data.",
            comment: "Subtitle for privacy and data screen"
        )
        static let localStorage = String(
            localized: "privacy.local_storage",
            defaultValue: "This version of the app stores your profile, check-ins, symptom logs, alerts, and reminder settings on this device only. The app does not include account sync, cloud backup, clinician dashboard access, or background review by the developer.",
            comment: "Privacy card about local storage"
        )
        static let sharing = String(
            localized: "privacy.sharing",
            defaultValue: "Provider summaries or contact actions only happen when you explicitly choose to share, text, email, or call. The app does not automatically send recovery information to clinicians, family members, support contacts, or emergency contacts.",
            comment: "Privacy card about sharing behavior"
        )
        static let reminders = String(
            localized: "privacy.reminders",
            defaultValue: "Daily reminders use local notifications scheduled on this device. Turning reminders on asks iPhone for notification permission, and those reminders are not monitored by a clinician or emergency service.",
            comment: "Privacy card about reminders"
        )
        static let resettingData = String(
            localized: "privacy.resetting_data",
            defaultValue: "You can delete all local app data from the Profile screen. This removes saved recovery information from the app on this device and returns the app to its first-run state.",
            comment: "Privacy card about deleting local data"
        )
        static let importantLimits = String(
            localized: "privacy.important_limits",
            defaultValue: "This app is a support and tracking tool. It is not medical advice, not a medical device, and not emergency monitoring. If symptoms feel severe, sudden, or fast-changing, seek urgent medical care or call 911 right away.",
            comment: "Privacy card about product limits"
        )
    }

    enum Onboarding {
        static let emergencySupportSlide = String(
            localized: "onboarding.hero.clear_support",
            defaultValue: "Use alerts, symptom logging, and care-team shortcuts when you need them most, while still seeking urgent care for emergencies.",
            comment: "Onboarding hero slide describing alerts and emergency limitations"
        )
    }

    enum Alerts {
        static let screenSubtitle = String(
            localized: "alerts.screen_subtitle",
            defaultValue: "Review symptoms or patterns that may need follow-up or urgent care. Alerts support your judgment but do not replace medical evaluation.",
            comment: "Subtitle for alerts screen"
        )
        static let urgentGuidance = String(
            localized: "alerts.urgent_guidance",
            defaultValue: "If symptoms are severe, sudden, or worsening quickly, seek urgent or emergency care right away or call 911.",
            comment: "Guidance text shown for urgent alerts"
        )
        static let urgentActionNoContact = String(
            localized: "alerts.urgent_action_no_contact",
            defaultValue: "If this feels severe, sudden, or fast-changing, seek urgent or emergency care now or call 911. Add an emergency contact in Profile if you also want a quick support call option.",
            comment: "Action text for urgent alert when no emergency contact exists"
        )
        static let urgentActionWithContact = String(
            localized: "alerts.urgent_action_with_contact",
            defaultValue: "If this feels severe, sudden, or fast-changing, seek urgent or emergency care now or call 911, then contact your support person if needed.",
            comment: "Action text for urgent alert when an emergency contact exists"
        )
    }

    enum CheckIn {
        static let urgentSummary = String(
            localized: "checkin.post_save.urgent_summary",
            defaultValue: "Your check-in raised one or more urgent concerns. If you have severe symptoms, very heavy bleeding, chest pain, trouble breathing, or emergency-range blood pressure, seek urgent medical care now or call 911.",
            comment: "Summary shown after saving a check-in with urgent alerts"
        )
        static let attentionSummary = String(
            localized: "checkin.post_save.attention_summary",
            defaultValue: "Your check-in was saved, and one or more concerns were noted to watch closely and discuss with your care team. This app cannot confirm whether a symptom is safe to watch at home.",
            comment: "Summary shown after saving a check-in with non-urgent alerts"
        )
        static let urgentAlertDetail = String(
            localized: "checkin.post_save.urgent_alert_detail",
            defaultValue: "This can be a postpartum warning sign and may need urgent medical attention. If it feels severe or fast-changing, seek care now or call 911.",
            comment: "Detail text shown on urgent evaluated alert cards after saving a check-in"
        )
        static func providerShortcut(named name: String) -> String {
            String(
                localized: "checkin.post_save.provider_shortcut_named",
                defaultValue: "Your saved care team contact is \(name). Use this shortcut if they have asked you to text updates.",
                comment: "Post-save check-in note when a named care team contact exists"
            )
        }
        static let providerShortcutMissing = String(
            localized: "checkin.post_save.provider_shortcut_missing",
            defaultValue: "Add a care team contact in Profile to turn this into a quick contact option.",
            comment: "Post-save check-in note when no care team contact exists"
        )
    }

    enum Symptoms {
        static let chestPain = String(
            localized: "symptom.note.chest_pain",
            defaultValue: "Chest pain or trouble breathing can be emergencies after delivery. If symptoms feel severe or sudden, seek emergency care now or call 911.",
            comment: "Care note for chest pain or shortness of breath symptom"
        )
        static let heavyBleeding = String(
            localized: "symptom.note.heavy_bleeding",
            defaultValue: "Very heavy bleeding, soaking pads quickly, or passing large clots can need urgent medical attention. If bleeding feels severe or you feel faint, seek emergency care now.",
            comment: "Care note for heavy bleeding symptom"
        )
        static let severeHeadache = String(
            localized: "symptom.note.severe_headache",
            defaultValue: "A severe postpartum headache, especially with vision changes or high blood pressure, should be taken seriously and may need urgent evaluation.",
            comment: "Care note for severe headache symptom"
        )
        static let legPainSwelling = String(
            localized: "symptom.note.leg_pain_swelling",
            defaultValue: "One-sided leg pain, warmth, or swelling can be a blood clot warning sign and should be assessed promptly.",
            comment: "Care note for leg pain or swelling symptom"
        )
        static let fever = String(
            localized: "symptom.note.fever",
            defaultValue: "A postpartum fever can be a sign of infection, especially if you also feel chills, worsening pain, or feel much sicker than expected.",
            comment: "Care note for fever symptom"
        )
    }

    enum Resources {
        static let warningSignsSubtitle = String(
            localized: "resources.warning_signs.subtitle",
            defaultValue: "If these show up, contact your care team promptly. For severe, sudden, or fast-changing symptoms, seek urgent or emergency care right away.",
            comment: "Subtitle for resources warning signs section"
        )
        static let chestPain = String(
            localized: "resources.warning_signs.chest_pain",
            defaultValue: "These symptoms need urgent evaluation right away. Call 911 if they feel severe or sudden.",
            comment: "Warning sign detail for chest pain or trouble breathing"
        )
        static let legPainSwelling = String(
            localized: "resources.warning_signs.leg_pain_swelling",
            defaultValue: "Pain, warmth, or swelling in one leg can signal a clot and should be evaluated promptly.",
            comment: "Warning sign detail for one-sided leg pain or swelling"
        )
        static let severeHeadache = String(
            localized: "resources.warning_signs.severe_headache",
            defaultValue: "This can be a postpartum warning sign, especially with swelling or high blood pressure symptoms, and may need urgent evaluation.",
            comment: "Warning sign detail for severe headache or vision changes"
        )
        static let emotionalEmergency = String(
            localized: "resources.warning_signs.emotional_emergency",
            defaultValue: "Thoughts of self-harm, panic, or feeling unable to care for yourself or baby are emergencies. Call 911 or go to the nearest emergency department.",
            comment: "Warning sign detail for emotional emergency"
        )
    }
}
