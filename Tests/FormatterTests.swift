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
}
