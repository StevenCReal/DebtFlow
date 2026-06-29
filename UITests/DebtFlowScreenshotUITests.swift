import XCTest

final class DebtFlowScreenshotUITests: XCTestCase {
    private var app: XCUIApplication!
    private var labels = Labels.zhHans
    private var config = RunConfig()
    private var outputDirectory: URL!

    override func setUpWithError() throws {
        continueAfterFailure = false
        config = RunConfig.load()
        let outputName = config.output
        labels = Labels(language: config.language)
        outputDirectory = URL(fileURLWithPath: "/tmp/debtflow-screenshots/\(outputName)", isDirectory: true)
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
    }

    @MainActor
    func testV11ScreenshotWalkthrough() throws {
        app = XCUIApplication()
        app.launchArguments += [
            "-AppleLanguages", "(\(config.language))",
            "-AppleLocale", config.locale
        ]
        app.launch()

        completeOnboardingIfNeeded()
        saveScreenshot("01-dashboard")

        swipeToButton(labels.viewPlan)
        tapIfExists(app.buttons[labels.viewPlan])
        XCTAssertTrue(app.staticTexts[labels.planTab].waitForExistence(timeout: 3))
        saveScreenshot("02-plan-avalanche")

        tapStrategy(labels.snowball)
        saveScreenshot("03-plan-snowball")

        tapStrategy(labels.custom)
        saveScreenshot("04-plan-custom")

        swipeToButton(labels.quickPay)
        saveScreenshot("05-plan-actions")

        tapIfExists(app.buttons[labels.quickPay])
        XCTAssertTrue(app.staticTexts[labels.quickPaymentTitle].waitForExistence(timeout: 3))
        saveScreenshot("06-quick-payment")
        tapIfExists(app.buttons[labels.cancel])

        swipeToButton(labels.compare)
        tapIfExists(app.buttons[labels.compare])
        XCTAssertTrue(app.staticTexts[labels.scenarioTitle].waitForExistence(timeout: 3))
        saveScreenshot("07-scenario-comparison")
        tapIfExists(app.buttons[labels.done])

        swipeToButton(labels.reviewPlanAction)
        tapIfExists(app.buttons[labels.reviewPlanAction])
        XCTAssertTrue(app.staticTexts[labels.monthlyReviewHeadline].waitForExistence(timeout: 3))
        saveScreenshot("08-monthly-review-cashflow")

        tapIfExists(app.buttons[labels.next])
        saveScreenshot("09-monthly-review-payments")

        tapIfExists(app.buttons[labels.next])
        saveScreenshot("10-monthly-review-balances")

        tapIfExists(app.buttons[labels.next])
        saveScreenshot("11-monthly-review-summary")

        tapIfExists(app.buttons[labels.close])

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
        XCTAssertTrue(app.staticTexts[labels.exportTitle].waitForExistence(timeout: 3))
        saveScreenshot("16-profile-export")
    }

    @MainActor
    private func completeOnboardingIfNeeded() {
        guard app.buttons[labels.continueOnboarding].waitForExistence(timeout: 3) else {
            return
        }
        app.buttons[labels.continueOnboarding].tap()
        app.buttons[labels.continueOnboarding].tap()
        app.buttons[labels.finishOnboarding].tap()
        XCTAssertTrue(app.staticTexts[labels.dashboardTab].waitForExistence(timeout: 3))
    }

    @MainActor
    private func tapStrategy(_ title: String) {
        let button = app.buttons[title]
        if button.waitForExistence(timeout: 1) {
            button.tap()
            return
        }

        let index: CGFloat
        switch title {
        case labels.snowball:
            index = 0.50
        case labels.custom:
            index = 0.78
        default:
            index = 0.22
        }

        app.coordinate(withNormalizedOffset: CGVector(dx: index, dy: 0.43)).tap()
    }

    @MainActor
    private func tapTab(at index: Int) {
        let positions: [CGFloat] = [0.19, 0.35, 0.50, 0.66, 0.81]
        app.coordinate(withNormalizedOffset: CGVector(dx: positions[index], dy: 0.94)).tap()
    }

    @MainActor
    private func swipeToButton(_ title: String) {
        for _ in 0..<12 {
            if app.buttons[title].exists && app.buttons[title].isHittable {
                return
            }
            scrollContentUp()
        }
        XCTAssertTrue(app.buttons[title].exists && app.buttons[title].isHittable, "Expected hittable button after scrolling: \(title)")
    }

    @MainActor
    private func tapIfExists(_ element: XCUIElement) {
        XCTAssertTrue(element.waitForExistence(timeout: 3), "Expected element to exist: \(element)")
        for _ in 0..<12 where !element.isHittable {
            scrollContentUp()
        }
        if element.isHittable {
            element.tap()
            return
        }

        XCTAssertTrue(element.exists, "Expected element to exist before coordinate fallback: \(element)")
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2)).tap()
    }

    @MainActor
    private func scrollContentUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.84))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.14))
        start.press(forDuration: 0.03, thenDragTo: end)
    }

    @MainActor
    private func saveScreenshot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let url = outputDirectory.appendingPathComponent("\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
        add(XCTAttachment(screenshot: screenshot))
    }
}

private struct RunConfig: Decodable {
    var language: String = "zh-Hans"
    var locale: String = "zh_Hans"
    var output: String = "v1_1_ui_tests"

    static func load(fileURL: URL = URL(fileURLWithPath: "/tmp/debtflow-ui-test-config.json")) -> RunConfig {
        guard let data = try? Data(contentsOf: fileURL),
              let config = try? JSONDecoder().decode(RunConfig.self, from: data) else {
            return RunConfig()
        }
        return config
    }
}

private struct Labels {
    var dashboardTab: String
    var planTab: String
    var viewPlan: String
    var snowball: String
    var custom: String
    var quickPay: String
    var quickPaymentTitle: String
    var cancel: String
    var compare: String
    var scenarioTitle: String
    var done: String
    var startReview: String
    var reviewPlanAction: String
    var monthlyReviewTitle: String
    var monthlyReviewHeadline: String
    var next: String
    var close: String
    var continueOnboarding: String
    var finishOnboarding: String
    var exportTitle: String

    static let zhHans = Labels(
        dashboardTab: "首页",
        planTab: "计划",
        viewPlan: "查看计划",
        snowball: "雪球法",
        custom: "自定义",
        quickPay: "快速还款",
        quickPaymentTitle: "快速记录还款",
        cancel: "取消",
        compare: "对比",
        scenarioTitle: "场景对比",
        done: "完成",
        startReview: "开始复盘",
        reviewPlanAction: "复盘",
        monthlyReviewTitle: "月度复盘",
        monthlyReviewHeadline: "复盘本月情况",
        next: "下一步",
        close: "关闭",
        continueOnboarding: "继续",
        finishOnboarding: "开始规划",
        exportTitle: "导出"
    )

    static let english = Labels(
        dashboardTab: "Dashboard",
        planTab: "Plan",
        viewPlan: "View your plan",
        snowball: "Snowball",
        custom: "Custom",
        quickPay: "Quick pay",
        quickPaymentTitle: "Quick Payment Recording",
        cancel: "Cancel",
        compare: "Compare",
        scenarioTitle: "Scenario Comparison",
        done: "Done",
        startReview: "Start review",
        reviewPlanAction: "Review",
        monthlyReviewTitle: "Monthly Review",
        monthlyReviewHeadline: "Review this month",
        next: "Next",
        close: "Close",
        continueOnboarding: "Continue",
        finishOnboarding: "Start planning",
        exportTitle: "Export"
    )

    init(language: String) {
        self = language.hasPrefix("en") ? .english : .zhHans
    }

    private init(
        dashboardTab: String,
        planTab: String,
        viewPlan: String,
        snowball: String,
        custom: String,
        quickPay: String,
        quickPaymentTitle: String,
        cancel: String,
        compare: String,
        scenarioTitle: String,
        done: String,
        startReview: String,
        reviewPlanAction: String,
        monthlyReviewTitle: String,
        monthlyReviewHeadline: String,
        next: String,
        close: String,
        continueOnboarding: String,
        finishOnboarding: String,
        exportTitle: String
    ) {
        self.dashboardTab = dashboardTab
        self.planTab = planTab
        self.viewPlan = viewPlan
        self.snowball = snowball
        self.custom = custom
        self.quickPay = quickPay
        self.quickPaymentTitle = quickPaymentTitle
        self.cancel = cancel
        self.compare = compare
        self.scenarioTitle = scenarioTitle
        self.done = done
        self.startReview = startReview
        self.reviewPlanAction = reviewPlanAction
        self.monthlyReviewTitle = monthlyReviewTitle
        self.monthlyReviewHeadline = monthlyReviewHeadline
        self.next = next
        self.close = close
        self.continueOnboarding = continueOnboarding
        self.finishOnboarding = finishOnboarding
        self.exportTitle = exportTitle
    }
}
