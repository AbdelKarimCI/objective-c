import Foundation
import WidgetKit
import WebApiClientShared

@available(iOSApplicationExtension 17.0, *)
public struct InvoiceSummaryEntry: TimelineEntry {
    public let date: Date
    public let snapshot: InvoiceSummarySnapshot
    public let configuration: InvoiceSummaryConfigurationIntent

    public init(date: Date,
                snapshot: InvoiceSummarySnapshot,
                configuration: InvoiceSummaryConfigurationIntent) {
        self.date = date
        self.snapshot = snapshot
        self.configuration = configuration
    }
}
