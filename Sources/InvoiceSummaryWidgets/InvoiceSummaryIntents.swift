import AppIntents
import WidgetKit
import WebApiClientShared

@available(iOSApplicationExtension 17.0, *)
public struct InvoiceSummaryConfigurationIntent: AppIntent {
    public static var title: LocalizedStringResource = "Invoice Summary"
    public static var description = IntentDescription("Choose how many outstanding invoices appear in the widget.")

    @Parameter(
        title: "Maximum invoices",
        default: 3,
        inclusiveRange: (1, 6)
    )
    public var maxInvoices: Int

    public init() {
        self.maxInvoices = 3
    }

    public static var parameterSummary: some ParameterSummary {
        Summary("Show \(\.$maxInvoices) invoices")
    }
}

@available(iOSApplicationExtension 17.0, *)
public struct MarkInvoicePaidIntent: AppIntent {
    public static var title: LocalizedStringResource = "Mark as Paid"
    public static var description = IntentDescription("Remove the invoice from the outstanding list.")
    public static var openAppWhenRun = false

    @Parameter(title: "Invoice number")
    public var invoiceNumber: String

    public init() {
        self.invoiceNumber = ""
    }

    public init(invoiceNumber: String) {
        self.invoiceNumber = invoiceNumber
    }

    public func perform() async throws -> some IntentResult {
        let store = WidgetSummaryStore(suiteName: WidgetEnvironment.suiteName)
        guard var snapshot = store.loadSnapshot() else {
            return .result()
        }

        let removed = snapshot.invoices.first(where: { $0.number == invoiceNumber })
        snapshot.invoices.removeAll { $0.number == invoiceNumber }
        snapshot.totalInvoices = snapshot.invoices.count

        if let removed {
            snapshot.totalAmount -= removed.total
            if snapshot.totalAmount < 0 { snapshot.totalAmount = 0 }
            let formatter = NumberFormatter()
            formatter.locale = Locale(identifier: snapshot.localeIdentifier)
            formatter.numberStyle = .currency
            formatter.currencyCode = snapshot.currencyCode
            snapshot.formattedTotalAmount = formatter.string(from: NSDecimalNumber(decimal: snapshot.totalAmount))
                ?? snapshot.formattedTotalAmount
        }

        snapshot.generatedAt = Date()
        _ = store.write(snapshot: snapshot, shouldReloadWidget: true)
        return .result()
    }
}
