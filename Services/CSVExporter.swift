import Foundation

public enum CSVExporter {
    public static func exportDebts(_ debts: [Debt]) -> String {
        let rows = debts.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }.map { debt in
            [
                debt.id.uuidString,
                debt.name,
                debt.type.rawValue,
                debt.balance.formattedForCSV,
                debt.originalBalance.formattedForCSV,
                debt.apr.formattedForCSV,
                debt.minimumPayment.formattedForCSV,
                "\(debt.dueDay)",
                debt.priority.map(String.init) ?? "",
                debt.isActive ? "true" : "false"
            ]
        }

        return makeCSV(
            headers: ["id", "name", "type", "balance", "original_balance", "apr", "minimum_payment", "due_day", "priority", "is_active"],
            rows: rows
        )
    }

    public static func exportPayments(_ payments: [Payment], debts: [Debt]) -> String {
        let debtNamesByID = Dictionary(uniqueKeysWithValues: debts.map { ($0.id, $0.name) })
        let rows = payments.sorted { $0.date > $1.date }.map { payment in
            [
                payment.id.uuidString,
                payment.debtId.uuidString,
                debtNamesByID[payment.debtId] ?? "",
                payment.amount.formattedForCSV,
                formatDate(payment.date),
                payment.paymentType.rawValue,
                payment.note
            ]
        }

        return makeCSV(
            headers: ["id", "debt_id", "debt_name", "amount", "date", "payment_type", "note"],
            rows: rows
        )
    }

    private static func makeCSV(headers: [String], rows: [[String]]) -> String {
        ([headers] + rows)
            .map { row in row.map(escape).joined(separator: ",") }
            .joined(separator: "\n") + "\n"
    }

    private static func escape(_ value: String) -> String {
        guard value.contains(",") || value.contains("\"") || value.contains("\n") else {
            return value
        }

        return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }

    private static func formatDate(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
}

public enum CSVExportFileWriter {
    public static func writeDebtExport(_ debts: [Debt], directoryURL: URL = FileManager.default.temporaryDirectory) throws -> URL {
        try write(
            CSVExporter.exportDebts(debts),
            fileName: "debtflow-debts.csv",
            directoryURL: directoryURL
        )
    }

    public static func writePaymentExport(
        _ payments: [Payment],
        debts: [Debt],
        directoryURL: URL = FileManager.default.temporaryDirectory
    ) throws -> URL {
        try write(
            CSVExporter.exportPayments(payments, debts: debts),
            fileName: "debtflow-payments.csv",
            directoryURL: directoryURL
        )
    }

    private static func write(_ csv: String, fileName: String, directoryURL: URL) throws -> URL {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let fileURL = directoryURL.appendingPathComponent(fileName)
        try csv.data(using: .utf8)?.write(to: fileURL, options: [.atomic])
        return fileURL
    }
}

private extension Double {
    var formattedForCSV: String {
        formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    }
}
