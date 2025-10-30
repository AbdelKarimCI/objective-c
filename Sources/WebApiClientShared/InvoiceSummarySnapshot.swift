import Foundation

/// Snapshot used to synchronise invoice information between the main application and widgets.
public struct InvoiceSummarySnapshot: Codable, Equatable, Sendable {
    public struct Item: Codable, Identifiable, Equatable, Hashable, Sendable {
        public let id: UUID
        public let number: String
        public let client: String
        public let total: Decimal
        public let formattedTotal: String
        public let issueDate: Date?

        public init(id: UUID = UUID(),
                    number: String,
                    client: String,
                    total: Decimal,
                    formattedTotal: String,
                    issueDate: Date?) {
            self.id = id
            self.number = number
            self.client = client
            self.total = total
            self.formattedTotal = formattedTotal
            self.issueDate = issueDate
        }
    }

    public var totalInvoices: Int
    public var totalAmount: Decimal
    public var formattedTotalAmount: String
    public var generatedAt: Date
    public var currencyCode: String
    public var localeIdentifier: String
    public var invoices: [Item]

    public init(totalInvoices: Int,
                totalAmount: Decimal,
                formattedTotalAmount: String,
                generatedAt: Date,
                currencyCode: String,
                localeIdentifier: String,
                invoices: [Item]) {
        self.totalInvoices = totalInvoices
        self.totalAmount = totalAmount
        self.formattedTotalAmount = formattedTotalAmount
        self.generatedAt = generatedAt
        self.currencyCode = currencyCode
        self.localeIdentifier = localeIdentifier
        self.invoices = invoices
    }
}

// MARK: - Legacy dictionary interoperability

extension InvoiceSummarySnapshot {
    private enum LegacyKeys {
        static let summary = "widget.invoice.summary"
        static let totalInvoices = "totalInvoices"
        static let totalAmount = "totalAmount"
        static let generatedAt = "generatedAt"
        static let topInvoices = "topInvoices"
        static let number = "number"
        static let client = "client"
        static let total = "total"
        static let issueDate = "issueDate"
    }

    /// Serialises the snapshot using the historical dictionary layout the Objective-C client relied on.
    public func legacyDictionary(using formatter: ISO8601DateFormatter) -> [String: Any] {
        let invoicesPayload: [[String: Any]] = invoices.map { item in
            var payload: [String: Any] = [
                LegacyKeys.number: item.number,
                LegacyKeys.client: item.client,
                LegacyKeys.total: item.formattedTotal
            ]
            if let issueDate = item.issueDate {
                payload[LegacyKeys.issueDate] = formatter.string(from: issueDate)
            }
            return payload
        }
        return [
            LegacyKeys.totalInvoices: totalInvoices,
            LegacyKeys.totalAmount: formattedTotalAmount,
            LegacyKeys.generatedAt: formatter.string(from: generatedAt),
            LegacyKeys.topInvoices: invoicesPayload
        ]
    }

    /// Attempts to recreate a snapshot from the legacy dictionary structure stored in `UserDefaults`.
    public init?(legacyDictionary dictionary: [String: Any],
                 currencyCode: String,
                 localeIdentifier: String,
                 formatter: ISO8601DateFormatter) {
        guard let rawCount = dictionary[LegacyKeys.totalInvoices] as? Int else {
            return nil
        }
        guard let formattedTotal = dictionary[LegacyKeys.totalAmount] as? String else {
            return nil
        }
        let generatedAtString = dictionary[LegacyKeys.generatedAt] as? String
        let generatedAt = generatedAtString.flatMap { formatter.date(from: $0) } ?? Date()
        let invoicesRaw = dictionary[LegacyKeys.topInvoices] as? [[String: Any]] ?? []

        var invoices: [Item] = []
        invoices.reserveCapacity(invoicesRaw.count)
        let totalFormatter = NumberFormatter()
        totalFormatter.locale = Locale(identifier: localeIdentifier)
        totalFormatter.numberStyle = .currency
        totalFormatter.currencyCode = currencyCode

        for item in invoicesRaw {
            guard
                let number = item[LegacyKeys.number] as? String,
                let client = item[LegacyKeys.client] as? String
            else {
                continue
            }
            let formatted = item[LegacyKeys.total] as? String ?? "-"
            let issueString = item[LegacyKeys.issueDate] as? String
            let issueDate = issueString.flatMap { formatter.date(from: $0) }

            let total: Decimal
            if
                let formattedNumber = totalFormatter.number(from: formatted)
            {
                total = formattedNumber.decimalValue
            } else {
                total = .zero
            }
            invoices.append(Item(number: number,
                                 client: client,
                                 total: total,
                                 formattedTotal: formatted,
                                 issueDate: issueDate))
        }

        self.init(totalInvoices: rawCount,
                  totalAmount: invoices.map(\.total).reduce(Decimal.zero, +),
                  formattedTotalAmount: formattedTotal,
                  generatedAt: generatedAt,
                  currencyCode: currencyCode,
                  localeIdentifier: localeIdentifier,
                  invoices: invoices)
    }

    /// Provides sample data used for previews or placeholder content.
    public static func sample(currencyCode: String = "EUR",
                              localeIdentifier: String = Locale.autoupdatingCurrent.identifier,
                              generatedAt: Date = Date()) -> InvoiceSummarySnapshot {
        let locale = Locale(identifier: localeIdentifier)
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode

        let items: [Item] = [
            Item(number: "FAC-2024-001",
                 client: "Trillium Systems",
                 total: Decimal(1299.50),
                 formattedTotal: formatter.string(from: NSNumber(value: 1299.50)) ?? "EUR 1,299.50",
                 issueDate: Calendar.current.date(byAdding: .day, value: -2, to: generatedAt)),
            Item(number: "FAC-2024-002",
                 client: "Dupont SARL",
                 total: Decimal(987.20),
                 formattedTotal: formatter.string(from: NSNumber(value: 987.20)) ?? "EUR 987.20",
                 issueDate: Calendar.current.date(byAdding: .day, value: -7, to: generatedAt)),
            Item(number: "FAC-2024-003",
                 client: "Tech Alpha",
                 total: Decimal(645.90),
                 formattedTotal: formatter.string(from: NSNumber(value: 645.90)) ?? "EUR 645.90",
                 issueDate: Calendar.current.date(byAdding: .day, value: -12, to: generatedAt))
        ]

        let totalAmount = items.map(\.total).reduce(Decimal.zero, +)
        let formattedTotal = formatter.string(from: NSDecimalNumber(decimal: totalAmount)) ?? "EUR 2,932.60"
        return InvoiceSummarySnapshot(totalInvoices: items.count,
                                      totalAmount: totalAmount,
                                      formattedTotalAmount: formattedTotal,
                                      generatedAt: generatedAt,
                                      currencyCode: currencyCode,
                                      localeIdentifier: localeIdentifier,
                                      invoices: items)
    }
}
