import Foundation
import Testing
@testable import DebtFlow

@Suite("DebtFlow formatters")
struct FormatterTests {
    @Test
    func percentFormatterRoundsWholePercent() {
        #expect(DebtFlowFormatters.percent(0.324) == "32%")
    }

    @Test
    func currencyFormatterUsesCurrencyCode() {
        let locale = Locale(identifier: "en_US")
        #expect(DebtFlowFormatters.currency(7_700, currencyCode: "USD", locale: locale) == "$7,700")
    }

    @Test
    func greetingServiceUsesLocalHourBuckets() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current

        #expect(GreetingService.dashboardGreetingKey(date: Date(timeIntervalSince1970: 1_704_096_000), calendar: calendar) == "dashboard.greeting.morning")
        #expect(GreetingService.dashboardGreetingKey(date: Date(timeIntervalSince1970: 1_704_114_000), calendar: calendar) == "dashboard.greeting.afternoon")
        #expect(GreetingService.dashboardGreetingKey(date: Date(timeIntervalSince1970: 1_704_135_600), calendar: calendar) == "dashboard.greeting.evening")
    }
}
