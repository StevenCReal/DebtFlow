import Foundation
import Testing
@testable import DebtFlow

@Suite("Backup export")
struct BackupExporterTests {
    @Test
    func backupJSONIncludesCoreLocalData() throws {
        let backup = BackupExporter.makeBackup(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            payments: [Payment(debtId: SampleData.debts[0].id, amount: 100, date: fixedDate(), paymentType: .minimum)],
            preferences: .defaultDebtFlowPreferences,
            monthlyReviews: [],
            exportedAt: fixedDate()
        )

        let data = try BackupExporter.exportJSON(backup)
        let decoded = try JSONDecoder.debtFlowBackupDecoder.decode(DebtFlowBackup.self, from: data)

        #expect(decoded.schemaVersion == 1)
        #expect(decoded.debts == SampleData.debts)
        #expect(decoded.cashFlow == SampleData.cashFlow)
        #expect(decoded.payments.count == 1)
        #expect(decoded.preferences == .defaultDebtFlowPreferences)
    }

    @Test
    func backupFileWriterCreatesJSONFile() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("DebtFlowBackupTests")
            .appendingPathComponent(UUID().uuidString)

        let url = try BackupExportFileWriter.writeBackup(
            debts: SampleData.debts,
            cashFlow: SampleData.cashFlow,
            payments: [],
            preferences: .defaultDebtFlowPreferences,
            monthlyReviews: [],
            directoryURL: directory,
            exportedAt: fixedDate()
        )

        #expect(url.lastPathComponent == "debtflow-backup.json")
        #expect(try Data(contentsOf: url).contains(Data("schemaVersion".utf8)))
    }

    private func fixedDate() -> Date {
        Date(timeIntervalSince1970: 1_704_067_200)
    }
}

private extension JSONDecoder {
    static var debtFlowBackupDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
