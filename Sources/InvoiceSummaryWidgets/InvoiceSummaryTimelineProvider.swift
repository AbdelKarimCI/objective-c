import SwiftUI
import WidgetKit
import WebApiClientShared

@available(iOSApplicationExtension 17.0, *)
public struct InvoiceSummaryTimelineProvider: AppIntentTimelineProvider {
    public typealias Entry = InvoiceSummaryEntry
    public typealias Intent = InvoiceSummaryConfigurationIntent

    public init() {}

    public func placeholder(in context: Context) -> InvoiceSummaryEntry {
        let snapshot = InvoiceSummarySnapshot.sample()
        let configuration = InvoiceSummaryConfigurationIntent()
        return InvoiceSummaryEntry(date: Date(), snapshot: snapshot, configuration: configuration)
    }

    public func snapshot(for configuration: InvoiceSummaryConfigurationIntent,
                         in context: Context) -> InvoiceSummaryEntry {
        let store = WidgetSummaryStore(suiteName: WidgetEnvironment.suiteName)
        let snapshot = store.loadSnapshot() ?? InvoiceSummarySnapshot.sample()
        return InvoiceSummaryEntry(date: Date(), snapshot: snapshot, configuration: configuration)
    }

    public func timeline(for configuration: InvoiceSummaryConfigurationIntent,
                         in context: Context) async -> Timeline<InvoiceSummaryEntry> {
        let store = WidgetSummaryStore(suiteName: WidgetEnvironment.suiteName)
        let snapshot = store.loadSnapshot() ?? InvoiceSummarySnapshot.sample()
        let entry = InvoiceSummaryEntry(date: Date(), snapshot: snapshot, configuration: configuration)
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(refreshDate))
    }
}
