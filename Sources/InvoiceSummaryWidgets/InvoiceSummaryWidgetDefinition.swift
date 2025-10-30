
import SwiftUI
import WidgetKit
import WebApiClientShared

@available(iOSApplicationExtension 17.0, *)
public struct InvoiceSummaryWidgetDefinition: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: WidgetKind.invoiceSummary.rawValue,
            intent: InvoiceSummaryConfigurationIntent.self,
            provider: InvoiceSummaryTimelineProvider()
        ) { entry in
            InvoiceSummaryWidgetView(entry: entry)
        }
        .configurationDisplayName("Invoices summary")
        .description("Track outstanding invoices and mark them as paid from your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

@available(iOSApplicationExtension 17.0, *)
struct InvoiceSummaryWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: InvoiceSummaryEntry

    private var invoicesToDisplay: [InvoiceSummarySnapshot.Item] {
        Array(entry.snapshot.invoices.prefix(entry.configuration.maxInvoices))
    }

    var body: some View {
        switch family {
        case .systemSmall:
            smallView(snapshot: entry.snapshot)
        case .systemMedium:
            mediumView(snapshot: entry.snapshot)
        case .accessoryRectangular:
            accessoryRectangular(snapshot: entry.snapshot)
        default:
            mediumView(snapshot: entry.snapshot)
        }
    }

    private func smallView(snapshot: InvoiceSummarySnapshot) -> some View {
        ZStack {
            ContainerRelativeShape()
                .fill(.blue.gradient.opacity(0.85))
            VStack(alignment: .leading, spacing: 8) {
                Text("Outstanding")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.9))
                Text(snapshot.formattedTotalAmount)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.8)
                Text("\(snapshot.totalInvoices) open invoices")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Text(relativeDate(snapshot.generatedAt))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding()
        }
    }

    private func mediumView(snapshot: InvoiceSummarySnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            header(snapshot: snapshot)
            Divider()
            ForEach(invoicesToDisplay) { invoice in
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(invoice.number)
                            .font(.subheadline.weight(.semibold))
                        Text(invoice.client)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(invoice.formattedTotal)
                            .font(.subheadline.weight(.semibold))
                        Button(intent: MarkInvoicePaidIntent(invoiceNumber: invoice.number)) {
                            Label("Mark as paid", systemImage: "checkmark.circle.fill")
                                .labelStyle(.iconOnly)
                        }
                        .buttonStyle(.borderless)
                        .tint(.green)
                    }
                }
            }
            Spacer(minLength: 0)
            footer(snapshot: snapshot)
        }
        .padding()
        .background(.background)
    }

    private func accessoryRectangular(snapshot: InvoiceSummarySnapshot) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Invoices")
                .font(.headline)
            Text(snapshot.formattedTotalAmount)
                .font(.system(.body, design: .rounded).weight(.semibold))
            if let nextInvoice = invoicesToDisplay.first {
                Text("\(nextInvoice.client) - \(nextInvoice.formattedTotal)")
                    .font(.caption2)
                    .lineLimit(1)
            }
        }
    }

    private func header(snapshot: InvoiceSummarySnapshot) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Outstanding invoices")
                    .font(.headline)
                Text(snapshot.formattedTotalAmount)
                    .font(.title2.bold())
            }
            Spacer()
            Text("\(snapshot.totalInvoices)")
                .font(.title3.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.blue.opacity(0.12)))
        }
    }

    private func footer(snapshot: InvoiceSummarySnapshot) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "clock.arrow.2.circlepath")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("Updated \(relativeDate(snapshot.generatedAt))")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

@available(iOSApplicationExtension 17.0, *)
#Preview(as: .systemMedium) {
    InvoiceSummaryWidgetDefinition()
} timeline: {
    InvoiceSummaryEntry(date: Date(),
                        snapshot: .sample(),
                        configuration: InvoiceSummaryConfigurationIntent())
}
