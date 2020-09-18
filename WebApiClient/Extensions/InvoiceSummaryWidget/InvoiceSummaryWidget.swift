import WidgetKit
import SwiftUI
import UIKit

private let appGroupSuiteName = "group.com.example.webapiclient"
private let widgetSummaryKey = "widget.invoice.summary"
private let widgetGeneratedAtKey = "generatedAt"

struct InvoiceSummaryEntry: TimelineEntry {
    let date: Date
    let summary: InvoiceSummaryData
}

struct InvoiceSummaryData {
    let totalInvoices: Int
    let totalAmount: String
    let generatedAt: Date
    let topInvoices: [InvoiceSummaryItem]

    static var fallback: InvoiceSummaryData {
        InvoiceSummaryData(
            totalInvoices: 3,
            totalAmount: "EUR 3,250.00",
            generatedAt: Date(),
            topInvoices: [
                InvoiceSummaryItem(number: "FAC-2020-001", client: "Societe Trillium", total: "EUR 1,200.00", issueDate: Date()),
                InvoiceSummaryItem(number: "FAC-2020-002", client: "Dupont SARL", total: "EUR 1,050.00", issueDate: Date().addingTimeInterval(-86400)),
                InvoiceSummaryItem(number: "FAC-2020-003", client: "Tech Alpha", total: "EUR 1,000.00", issueDate: Date().addingTimeInterval(-172800))
            ]
        )
    }
}

struct InvoiceSummaryItem: Identifiable {
    let id = UUID()
    let number: String
    let client: String
    let total: String
    let issueDate: Date?
}

struct InvoiceSummaryProvider: TimelineProvider {
    private let store = InvoiceSummaryStore()

    func placeholder(in context: Context) -> InvoiceSummaryEntry {
        InvoiceSummaryEntry(date: Date(), summary: InvoiceSummaryData.fallback)
    }

    func getSnapshot(in context: Context, completion: @escaping (InvoiceSummaryEntry) -> Void) {
        let data = store.loadSummary() ?? InvoiceSummaryData.fallback
        completion(InvoiceSummaryEntry(date: Date(), summary: data))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<InvoiceSummaryEntry>) -> Void) {
        let entryDate = Date()
        let summary = store.loadSummary() ?? InvoiceSummaryData.fallback
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: entryDate) ?? entryDate.addingTimeInterval(1800)
        let entry = InvoiceSummaryEntry(date: entryDate, summary: summary)
        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }
}

struct InvoiceSummaryStore {
    private let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    func loadSummary() -> InvoiceSummaryData? {
        guard let defaults = UserDefaults(suiteName: appGroupSuiteName) else {
            return nil
        }
        guard let payload = defaults.dictionary(forKey: widgetSummaryKey) else {
            return nil
        }
        let totalInvoices = payload["totalInvoices"] as? Int ?? 0
        let totalAmount = payload["totalAmount"] as? String ?? "EUR 0.00"
        let generatedString = payload[widgetGeneratedAtKey] as? String
        let generatedAt = generatedString.flatMap { isoFormatter.date(from: $0) } ?? Date()
        let rawInvoices = payload["topInvoices"] as? [[String: Any]] ?? []
        let items: [InvoiceSummaryItem] = rawInvoices.compactMap { item in
            guard let number = item["number"] as? String else { return nil }
            let client = item["client"] as? String ?? "Client"
            let total = item["total"] as? String ?? "-"
            let issueString = item["issueDate"] as? String
            let issueDate = issueString.flatMap { isoFormatter.date(from: $0) }
            return InvoiceSummaryItem(number: number, client: client, total: total, issueDate: issueDate)
        }
        return InvoiceSummaryData(
            totalInvoices: totalInvoices,
            totalAmount: totalAmount,
            generatedAt: generatedAt,
            topInvoices: items
        )
    }
}

struct InvoiceSummaryWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: InvoiceSummaryProvider.Entry

    var body: some View {
        switch family {
        case .systemSmall:
            summarySmall(entry.summary)
        default:
            summaryMedium(entry.summary)
        }
    }

    @ViewBuilder
    private func summarySmall(_ summary: InvoiceSummaryData) -> some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(alignment: .leading, spacing: 6) {
                Text("Invoices")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                Text(summary.totalAmount)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text("\(summary.totalInvoices) open")
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding()
        }
    }

    @ViewBuilder
    private func summaryMedium(_ summary: InvoiceSummaryData) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Outstanding invoices")
                        .font(.headline)
                    Text(summary.totalAmount)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                Spacer()
                Text("\(summary.totalInvoices)")
                    .font(.title3)
                    .padding(8)
                    .background(Capsule().fill(Color.blue.opacity(0.1)))
            }
            Divider()
            ForEach(summary.topInvoices.prefix(3)) { invoice in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(invoice.number)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text(invoice.client)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text(invoice.total)
                        .font(.subheadline)
                        .fontWeight(.bold)
                }
            }
            Spacer(minLength: 0)
            Text("Updated \(relativeDate(summary.generatedAt))")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

@main
struct InvoiceSummaryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "InvoiceSummaryWidget", provider: InvoiceSummaryProvider()) { entry in
            InvoiceSummaryWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Invoices summary")
        .description("Follow outstanding invoices and amounts directly on your home screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct InvoiceSummaryWidget_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            InvoiceSummaryWidgetEntryView(entry: InvoiceSummaryEntry(date: Date(), summary: .fallback))
                .previewContext(WidgetPreviewContext(family: .systemSmall))
            InvoiceSummaryWidgetEntryView(entry: InvoiceSummaryEntry(date: Date(), summary: .fallback))
                .previewContext(WidgetPreviewContext(family: .systemMedium))
        }
    }
}
