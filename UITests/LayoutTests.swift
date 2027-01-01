import XCTest

final class LayoutTests: XCTestCase {
    @MainActor
    func testFullScreenAndControls() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 30))
        let screen = XCUIScreen.main.screenshot().image.size
        XCTAssertEqual(window.frame.height, screen.height, accuracy: 1, "letterboxed")
        XCTAssertEqual(window.frame.width, screen.width, accuracy: 1, "letterboxed")

        for title in ["النقاش", "سؤال سريع", "القصيد", "التلخيص", "الاختبارات"] {
            let button = app.buttons[title].firstMatch
            XCTAssertTrue(button.isHittable, title)
            XCTAssertTrue(window.frame.contains(button.frame), title)
            button.tap()
        }
        shot("home")

        for name in ["الإعدادات", "السجل"] {
            app.buttons[name].firstMatch.tap()
            let done = app.buttons["تم"].firstMatch
            XCTAssertTrue(done.waitForExistence(timeout: 10), name)
            shot(name == "السجل" ? "history" : "settings")
            done.tap()
            XCTAssertTrue(done.waitForNonExistence(timeout: 10), name)
        }

        let input = app.descendants(matching: .any)["input"].firstMatch
        input.tap()
        input.typeText("سؤال تجريبي")
        let send = app.buttons["إرسال"].firstMatch
        XCTAssertTrue(send.isHittable)
        XCTAssertTrue(window.frame.contains(send.frame))
        shot("typing")
        send.tap()
        XCTAssertTrue(app.buttons["تم"].firstMatch.waitForExistence(timeout: 10), "missing key opens settings")
    }

    @MainActor
    private func shot(_ name: String) {
        guard let prefix = ProcessInfo.processInfo.environment["SHOT"] else { return }
        Thread.sleep(forTimeInterval: 1)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(prefix)-\(name).png"))
    }
}
