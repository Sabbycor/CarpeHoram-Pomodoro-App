import XCTest

final class CarpeHoramUITests: XCTestCase {
    @MainActor
    func testTimerControlsAndStatsChartsAreAvailable() {
        let app = XCUIApplication()
        app.launch()

        app.buttons["start.open.pomodoro"].tap()
        let playPauseButton = app.buttons["timer.playPause.focus"]
        XCTAssertTrue(playPauseButton.waitForExistence(timeout: 5))
        playPauseButton.tap()
        XCTAssertTrue(playPauseButton.exists)
        playPauseButton.tap()

        let soundMenu = app.buttons["soundscape.menu"]
        XCTAssertTrue(soundMenu.waitForExistence(timeout: 5))
        soundMenu.tap()

        let ambientTrack = app.buttons["Medieval Music"]
        XCTAssertTrue(ambientTrack.waitForExistence(timeout: 5))
        ambientTrack.tap()
        XCTAssertEqual(soundMenu.value as? String, "Stopped")

        playPauseButton.tap()
        XCTAssertEqual(soundMenu.value as? String, "Playing")
        playPauseButton.tap()
        XCTAssertEqual(soundMenu.value as? String, "Stopped")

        soundMenu.tap()
        let noSound = app.buttons["None"]
        XCTAssertTrue(noSound.waitForExistence(timeout: 5))
        noSound.tap()
        XCTAssertEqual(soundMenu.value as? String, "Stopped")

        app.buttons["page.close"].tap()
        app.buttons["start.open.stats"].tap()

        let monthSelector = app.buttons["stats.period.month"]
        XCTAssertTrue(monthSelector.waitForExistence(timeout: 5))
        app.buttons["stats.period.day"].tap()
        monthSelector.tap()

        XCTAssertTrue(app.descendants(matching: .any)["stats.chart.donut"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["stats.chart.bar"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["stats.chart.line"].exists)
    }
}
