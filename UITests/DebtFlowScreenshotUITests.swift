import XCTest

@MainActor
final class DebtFlowScreenshotUITests: XCTestCase {
    private var app: XCUIApplication!
    private let outputDirectory = URL(fileURLWithPath: "/tmp/debtflow-screenshots/v1_1_ui_tests", isDirectory: true)

    override func setUpWithError() throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
    }

    func testV11ScreenshotWalkthrough() throws {
        app = XCUIApplication()
        app.launchArguments += [
            "-AppleLanguages", "(zh-Hans)",
            "-AppleLocale", "zh_Hans"
        ]
        app.launch()

        completeOnboardingIfNeeded()
        saveScreenshot("01-dashboard")

        tapIfExists(app.buttons["查看计划"])
        XCTAssertTrue(app.staticTexts["计划"].waitForExistence(timeout: 3))
        saveScreenshot("02-plan-avalanche")

        tapStrategy("雪球法")
        saveScreenshot("03-plan-snowball")

        tapStrategy("自定义")
        saveScreenshot("04-plan-custom")

        swipeToButton("快速还款")
        saveScreenshot("05-plan-actions")

        tapIfExists(app.buttons["快速还款"])
        XCTAssertTrue(app.staticTexts["快速记录还款"].waitForExistence(timeout: 3))
        saveScreenshot("06-quick-payment")
        tapIfExists(app.buttons["取消"])

        swipeToButton("对比")
        tapIfExists(app.buttons["对比"])
        XCTAssertTrue(app.staticTexts["场景对比"].waitForExistence(timeout: 3))
        saveScreenshot("07-scenario-comparison")
        tapIfExists(app.buttons["完成"])

        tapTab(at: 0)
        XCTAssertTrue(app.staticTexts["首页"].waitForExistence(timeout: 3))
        tapIfExists(app.buttons["开始复盘"])
        XCTAssertTrue(app.staticTexts["月度复盘"].waitForExistence(timeout: 3))
        saveScreenshot("08-monthly-review-cashflow")

        tapIfExists(app.buttons["下一步"])
        saveScreenshot("09-monthly-review-payments")

        tapIfExists(app.buttons["下一步"])
        saveScreenshot("10-monthly-review-balances")

        tapIfExists(app.buttons["下一步"])
        saveScreenshot("11-monthly-review-summary")

        tapIfExists(app.buttons["关闭"])

        tapTab(at: 1)
        saveScreenshot("12-plan-tab")

        tapTab(at: 2)
        saveScreenshot("13-milestones")

        tapTab(at: 3)
        saveScreenshot("14-accounts")

        tapTab(at: 4)
        saveScreenshot("15-profile")
        app.swipeUp()
        app.swipeUp()
        XCTAssertTrue(app.staticTexts["导出"].waitForExistence(timeout: 3))
        saveScreenshot("16-profile-export")
    }

    private func completeOnboardingIfNeeded() {
        guard app.buttons["继续"].waitForExistence(timeout: 3) else {
            return
        }
        app.buttons["继续"].tap()
        app.buttons["继续"].tap()
        app.buttons["开始规划"].tap()
        XCTAssertTrue(app.staticTexts["首页"].waitForExistence(timeout: 3))
    }

    private func tapStrategy(_ title: String) {
        let button = app.buttons[title]
        if button.waitForExistence(timeout: 1) {
            button.tap()
            return
        }

        let index: CGFloat
        switch title {
        case "雪球法":
            index = 0.50
        case "自定义":
            index = 0.78
        default:
            index = 0.22
        }

        app.coordinate(withNormalizedOffset: CGVector(dx: index, dy: 0.43)).tap()
    }

    private func tapTab(at index: Int) {
        let positions: [CGFloat] = [0.19, 0.35, 0.50, 0.66, 0.81]
        app.coordinate(withNormalizedOffset: CGVector(dx: positions[index], dy: 0.94)).tap()
    }

    private func swipeToButton(_ title: String) {
        for _ in 0..<5 {
            if app.buttons[title].exists {
                return
            }
            app.swipeUp()
        }
        XCTAssertTrue(app.buttons[title].exists, "Expected button after scrolling: \(title)")
    }

    private func tapIfExists(_ element: XCUIElement) {
        XCTAssertTrue(element.waitForExistence(timeout: 3), "Expected element to exist: \(element)")
        element.tap()
    }

    private func saveScreenshot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let url = outputDirectory.appendingPathComponent("\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
        add(XCTAttachment(screenshot: screenshot))
    }
}
