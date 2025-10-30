import Foundation
import WidgetKit

/// Handle persistence of invoice data for the Widget extension via `UserDefaults` (App Group).
public struct WidgetSummaryStore: Sendable {
    public struct Keys {
        public static let legacySummary = "widget.invoice.summary"
        public static let generatedAt = "generatedAt"
        public static let encodedSnapshot = "widget.invoice.snapshot.json"
    }

    private let suiteName: String
    private let defaults: UserDefaults
    private let isoFormatter: ISO8601DateFormatter

    public init(suiteName: String) {
        self.suiteName = suiteName
        self.defaults = UserDefaults(suiteName: suiteName) ?? .standard
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        self.isoFormatter = formatter
    }

    public func loadSnapshot() -> InvoiceSummarySnapshot? {
        if let data = defaults.data(forKey: Keys.encodedSnapshot) {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            if let snapshot = try? decoder.decode(InvoiceSummarySnapshot.self, from: data) {
                return snapshot
            }
        }

        let localeIdentifier = Locale.autoupdatingCurrent.identifier
        let currencyCode = Locale.autoupdatingCurrent.currency?.identifier ?? "EUR"

        guard let dictionary = defaults.dictionary(forKey: Keys.legacySummary) else {
            return nil
        }
        return InvoiceSummarySnapshot(
            legacyDictionary: dictionary,
            currencyCode: currencyCode,
            localeIdentifier: localeIdentifier,
            formatter: isoFormatter
        )
    }

    @discardableResult
    public func write(snapshot: InvoiceSummarySnapshot,
                      shouldReloadWidget: Bool = true,
                      widgetKind: WidgetKind = .invoiceSummary) -> Bool {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else {
            return false
        }
        defaults.set(data, forKey: Keys.encodedSnapshot)
        defaults.set(snapshot.legacyDictionary(using: isoFormatter), forKey: Keys.legacySummary)
        defaults.synchronize()

        if shouldReloadWidget, #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: widgetKind.rawValue)
        }
        return true
    }

    public func clear(widgetKind: WidgetKind = .invoiceSummary) {
        defaults.removeObject(forKey: Keys.legacySummary)
        defaults.removeObject(forKey: Keys.encodedSnapshot)
        defaults.synchronize()
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: widgetKind.rawValue)
        }
    }
}

public enum WidgetKind: String, Sendable {
    case invoiceSummary = "InvoiceSummaryWidget"
}
