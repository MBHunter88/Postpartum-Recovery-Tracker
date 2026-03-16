# Quality Verification Checklist

## First-Run Flow
- Launch with no local data and confirm onboarding begins at agreement
- Accept agreement and confirm profile step appears next
- Create a profile and confirm the user lands on the home screen
- Repeat first-run and choose "Maybe Later" to confirm the app still reaches home

## Empty-State Checks
- Confirm History shows its empty state with no check-ins
- Confirm Alerts shows its empty state with no alerts
- Confirm Recovery Timeline shows its empty state with no check-ins
- Confirm Provider Summary shows a no-data summary when no recent check-ins exist

## Daily Check-In
- Save a check-in with no alert conditions and confirm it returns cleanly to home
- Save a check-in with urgent values and confirm the alert sheet appears
- Edit the same-day check-in to remove the urgent values and confirm stale alerts are removed
- Save invalid temperature or blood pressure input and confirm validation blocks save

## Symptom Logging
- Log an urgent symptom and confirm an alert is created immediately
- Log a symptom with optional notes and confirm notes persist
- Confirm the home screen surfaces unresolved alerts after symptom logging

## Alert Lifecycle
- Mark an alert as resolved and confirm it moves to the resolved section
- Reopen a resolved alert and confirm it returns to the unresolved section
- Confirm provider and emergency contact call actions appear only when contact info exists

## Reminder Settings
- Enable reminders and confirm permission handling is understandable
- Change reminder time and confirm the saved state persists
- Disable reminders and confirm the saved state persists

## Reset And Privacy
- Open the privacy and data screen and confirm the copy matches product behavior
- Use Delete Local Data and confirm the app returns to first-run state
- Confirm reminder settings are cleared after reset

## Long-History Scenario
- Seed or create multiple check-ins across many days
- Confirm History remains readable and ordered newest first
- Confirm Recovery Timeline groups entries by day correctly
- Confirm Provider Summary continues to show the most recent 7-day window

## Accessibility Spot Checks
- Run the main flows with VoiceOver and confirm control names are understandable
- Increase Dynamic Type and confirm key screens remain usable
- Confirm actionable controls are not conveyed by color alone
- Confirm tap targets remain comfortable on alert and onboarding actions
