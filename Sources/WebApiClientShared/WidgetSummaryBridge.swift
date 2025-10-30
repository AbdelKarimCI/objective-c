import Foundation

/// Objective-C facing bridge used by the legacy client to expose invoice data to Swift.
@objc public final class WidgetSummaryBridge: NSObject {
    private enum PayloadKeys {
        static let number = "number"
        static let client = "client"
        static let total = "total"
        static let issuedAt = "issueDate"
    }

    /// Persists invoices to the shared app group storage so the widget can build its timeline.
    ///
    /// - Parameters:
    ///   - rawInvoices: Array of dictionaries describing invoices (`number`, `client`, `total`, `issueDate`).
    ///   - suiteName: App group suite name used to share data between the app and the widget extension.
    ///   - widgetKind: Widget identifier to reload after persisting data.
    ///   - currencyCode: Preferred currency code. When `nil`, the current locale currency will be used.
    ///   - localeIdentifier: Preferred locale for formatting. Defaults to the auto-updating current locale.
    ///   - generatedAt: Custom generation date. Defaults to the current date if omitted.
    @objc
    public static func persistInvoices(_ rawInvoices: NSArray,
                                       suiteName: NSString,
                                       widgetKind: NSString,
                                       currencyCode: NSString?,
                                       localeIdentifier: NSString?,
                                       generatedAt: NSDate?) {
        let locale = localeIdentifier.flatMap { Locale(identifier: $0 as String) } ?? .autoupdatingCurrent
        let currency = currencyCode?.description ?? locale.currency?.identifier ?? "EUR"
        let generationDate = generatedAt as Date? ?? Date()

        var invoices: [InvoiceSummarySnapshot.Item] = []
        invoices.reserveCapacity(rawInvoices.count)
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = currency

        var total: Decimal = .zero

        for case let entry as NSDictionary in rawInvoices {
            guard
                let number = entry[PayloadKeys.number] as? String,
                let client = entry[PayloadKeys.client] as? String
            else {
                continue
            }
            let issueDate = entry[PayloadKeys.issuedAt] as? Date
            let amount = WidgetSummaryBridge.decimalValue(for: entry[PayloadKeys.total])
            total += amount
            let formattedTotal = formatter.string(from: NSDecimalNumber(decimal: amount)) ?? "-"
            invoices.append(
                InvoiceSummarySnapshot.Item(number: number,
                                            client: client,
                                            total: amount,
                                            formattedTotal: formattedTotal,
                                            issueDate: issueDate)
            )
        }

        // Sort by value then by issue date to keep the timeline predictable.
        invoices.sort { lhs, rhs in
            if lhs.total == rhs.total {
                switch (lhs.issueDate, rhs.issueDate) {
                case let (l?, r?):
                    return l > r
                case (.some, .none):
                    return true
                case (.none, .some):
                    return false
                default:
                    return lhs.number < rhs.number
                }
            }
            return lhs.total > rhs.total
        }

        let formattedTotal = formatter.string(from: NSDecimalNumber(decimal: total)) ?? "-"
        let snapshot = InvoiceSummarySnapshot(totalInvoices: invoices.count,
                                              totalAmount: total,
                                              formattedTotalAmount: formattedTotal,
                                              generatedAt: generationDate,
                                              currencyCode: currency,
                                              localeIdentifier: locale.identifier,
                                              invoices: invoices)

        let suite = suiteName as String
        WidgetEnvironment.configure(appGroupSuiteName: suite)
        let store = WidgetSummaryStore(suiteName: suite)
        _ = store.write(snapshot: snapshot, shouldReloadWidget: true, widgetKind: WidgetKind(rawValue: widgetKind as String) ?? .invoiceSummary)
    }

    /// Clears any persisted snapshot.
    @objc
    public static func clearSnapshot(withSuiteName suiteName: NSString,
                                     widgetKind: NSString) {
        let suite = suiteName as String
        WidgetEnvironment.configure(appGroupSuiteName: suite)
        let store = WidgetSummaryStore(suiteName: suite)
        store.clear(widgetKind: WidgetKind(rawValue: widgetKind as String) ?? .invoiceSummary)
    }

    private static func decimalValue(for anyValue: Any?) -> Decimal {
        switch anyValue {
        case let decimal as Decimal:
            return decimal
        case let number as NSDecimalNumber:
            return number.decimalValue
        case let number as NSNumber:
            return number.decimalValue
        case let string as NSString:
            let cleaned = string.replacingOccurrences(of: "[^0-9,.-]",
                                                      with: "",
                                                      options: [.regularExpression])
            return Decimal(string: cleaned.replacingOccurrences(of: ",", with: ".")) ?? .zero
        default:
            return .zero
        }
    }
}
