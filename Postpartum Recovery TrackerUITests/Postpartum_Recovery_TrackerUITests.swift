import XCTest

final class Postpartum_Recovery_TrackerUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOnboardingFlowAllowsCreatingProfile() throws {
        let app = launchApp()

        let agreeToggle = app.switches["onboarding.agreeToggle"]
        XCTAssertTrue(agreeToggle.waitForExistence(timeout: 5))
        agreeToggle.tap()

        app.buttons["onboarding.continueButton"].tap()

        let nameField = app.textFields["onboarding.nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Jamie")

        app.buttons["onboarding.createProfileButton"].tap()

        XCTAssertTrue(app.buttons["welcome.dailyCheckInButton"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSymptomLoggingCreatesAlert() throws {
        let app = launchApp(skipOnboarding: true)

        let logSymptomButton = app.buttons["welcome.logSymptomButton"]
        XCTAssertTrue(logSymptomButton.waitForExistence(timeout: 5))
        logSymptomButton.tap()

        let chestPainButton = app.buttons["symptom.chestPain"]
        XCTAssertTrue(chestPainButton.waitForExistence(timeout: 5))
        chestPainButton.tap()

        let notesField = app.textFields["symptom.notesField"]
        XCTAssertTrue(notesField.waitForExistence(timeout: 5))
        notesField.tap()
        notesField.typeText("Started suddenly")

        app.buttons["symptom.saveButton"].tap()

        XCTAssertTrue(app.staticTexts["Check in with your care team"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()

        XCTAssertTrue(app.buttons["welcome.reviewAlertsButton"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testAlertCanBeMarkedResolved() throws {
        let app = launchApp(skipOnboarding: true)

        app.buttons["welcome.logSymptomButton"].tap()
        app.buttons["symptom.heavyBleeding"].tap()
        app.buttons["symptom.saveButton"].tap()
        app.buttons["Done"].tap()

        let reviewAlertsButton = app.buttons["welcome.reviewAlertsButton"]
        XCTAssertTrue(reviewAlertsButton.waitForExistence(timeout: 5))
        reviewAlertsButton.tap()

        let resolveButton = app.buttons["alerts.resolveButton"].firstMatch
        XCTAssertTrue(resolveButton.waitForExistence(timeout: 5))
        resolveButton.tap()

        XCTAssertTrue(app.staticTexts["Resolved"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDailyCheckInFlowCanSaveUrgentEntry() throws {
        let app = launchApp(skipOnboarding: true)

        let dailyCheckInButton = app.buttons["welcome.dailyCheckInButton"]
        XCTAssertTrue(dailyCheckInButton.waitForExistence(timeout: 5))
        dailyCheckInButton.tap()

        let nextButton = app.buttons["checkin.nextButton"]
        XCTAssertTrue(nextButton.waitForExistence(timeout: 5))

        nextButton.tap()
        nextButton.tap()
        nextButton.tap()
        nextButton.tap()

        let temperatureField = app.textFields["checkin.temperatureField"]
        XCTAssertTrue(temperatureField.waitForExistence(timeout: 5))
        temperatureField.tap()
        temperatureField.typeText("100.8")

        nextButton.tap()

        let notesField = app.textFields["checkin.notesField"]
        XCTAssertTrue(notesField.waitForExistence(timeout: 5))
        notesField.tap()
        notesField.typeText("Feeling warmer than usual")

        nextButton.tap()

        let saveButton = app.buttons["checkin.saveButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["Check in with your care team"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            _ = launchApp()
        }
    }

    @discardableResult
    private func launchApp(skipOnboarding: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("UITESTS")
        if skipOnboarding {
            app.launchArguments.append("UITEST_SKIP_ONBOARDING")
        }
        app.launch()
        return app
    }
}
