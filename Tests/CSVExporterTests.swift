import Foundation
import Testing
@testable import DebtFlow

@Suite("CSV export")
struct CSVExporterTests {
    @Test
    func debtExportIncludesHeaderAndStableSortedRows() {
        let csv = CSVExporter.exportDebts(SampleData.debts)
        let lines = csv.split(separator: "\n", omittingEmptySubsequences: false)

        #expect(lines.first == "id,name,type,balance,original_balance,apr,minimum_payment,due_day,priority,is_active")
        #expect(lines[1].contains("Chase Card"))
        #expect(lines[2].contains("Friend Loan"))
        #expect(lines[3].contains("Personal Loan"))
    }

    @Test
    func paymentExportIncludesDebtNamesAndSortsNewestFirst() {
        let debtID = SampleData.debts[0].id
        let older = Payment(
            debtId: debtID,
            amount: 100,
            date: Date(timeIntervalSince1970: 100),
            note: "older",
            paymentType: .minimum
        )
        let newer = Payment(
            debtId: debtID,
            amount: 200,
            date: Date(timeIntervalSince1970: 200),
            note: "newer",
            paymentType: .extra
        )

        let csv = CSVExporter.exportPayments([older, newer], debts: SampleData.debts)
        let lines = csv.split(separator: "\n", omittingEmptySubsequences: false)

        #expect(lines.first == "id,debt_id,debt_name,amount,date,payment_type,note")
        #expect(lines[1].contains("newer"))
        #expect(lines[2].contains("older"))
        #expect(lines[1].contains("Chase Card"))
    }

    @Test
    func exporterEscapesCommasQuotesAndNewlines() {
        let debt = Debt(
            name: "Card, \"Travel\"",
            type: .creditCard,
            balance: 10,
            originalBalance: 20,
            apr: 1.5,
            minimumPayment: 5,
            dueDay: 3
        )
        let payment = Payment(
            debtId: debt.id,
            amount: 5,
            date: Date(timeIntervalSince1970: 300),
            note: "line one\nline, \"two\"",
            paymentType: .custom
        )

        let debtCSV = CSVExporter.exportDebts([debt])
        let paymentCSV = CSVExporter.exportPayments([payment], debts: [debt])

        #expect(debtCSV.contains("\"Card, \"\"Travel\"\"\""))
        #expect(paymentCSV.contains("\"line one\nline, \"\"two\"\"\""))
    }

    @Test
    func fileWriterCreatesDebtAndPaymentCSVFiles() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("DebtFlowCSVTests")
            .appendingPathComponent(UUID().uuidString)
        let payment = Payment(
            debtId: SampleData.debts[0].id,
            amount: 125,
            date: Date(timeIntervalSince1970: 500),
            paymentType: .extra
        )

        let debtURL = try CSVExportFileWriter.writeDebtExport(SampleData.debts, directoryURL: directory)
        let paymentURL = try CSVExportFileWriter.writePaymentExport([payment], debts: SampleData.debts, directoryURL: directory)

        #expect(debtURL.lastPathComponent == "debtflow-debts.csv")
        #expect(paymentURL.lastPathComponent == "debtflow-payments.csv")
        #expect(try String(contentsOf: debtURL, encoding: .utf8).contains("Chase Card"))
        #expect(try String(contentsOf: paymentURL, encoding: .utf8).contains("125"))
    }
}
