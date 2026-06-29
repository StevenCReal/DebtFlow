import Foundation

public enum BackupExporter {
    public static func makeBackup(
        debts: [Debt],
        cashFlow: CashFlow,
        payments: [Payment],
        preferences: UserPreferences,
        monthlyReviews: [MonthlyReview],
        exportedAt: Date = Date()
    ) -> DebtFlowBackup {
        DebtFlowBackup(
            exportedAt: exportedAt,
            debts: debts,
            cashFlow: cashFlow,
            payments: payments,
            preferences: preferences,
            monthlyReviews: monthlyReviews
        )
    }

    public static func exportJSON(_ backup: DebtFlowBackup) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(backup)
    }
}

public enum BackupExportFileWriter {
    public static func writeBackup(
        debts: [Debt],
        cashFlow: CashFlow,
        payments: [Payment],
        preferences: UserPreferences,
        monthlyReviews: [MonthlyReview],
        directoryURL: URL = FileManager.default.temporaryDirectory,
        exportedAt: Date = Date()
    ) throws -> URL {
        let backup = BackupExporter.makeBackup(
            debts: debts,
            cashFlow: cashFlow,
            payments: payments,
            preferences: preferences,
            monthlyReviews: monthlyReviews,
            exportedAt: exportedAt
        )
        let data = try BackupExporter.exportJSON(backup)
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let fileURL = directoryURL.appendingPathComponent("debtflow-backup.json")
        try data.write(to: fileURL, options: [.atomic])
        return fileURL
    }
}
