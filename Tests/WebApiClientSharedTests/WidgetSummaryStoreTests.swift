import XCTest
@testable import WebApiClientShared

final class WidgetSummaryStoreTests: XCTestCase {
    func testEncodingAndDecodingSnapshot() throws {
        let suiteName = "group.test.webapiclient.\(UUID().uuidString)"
        let store = WidgetSummaryStore(suiteName: suiteName)
        let snapshot = InvoiceSummarySnapshot.sample()

        XCTAssertTrue(store.write(snapshot: snapshot, shouldReloadWidget: false))
        let restored = store.loadSnapshot()
        XCTAssertNotNil(restored)
        XCTAssertEqual(restored?.totalInvoices, snapshot.totalInvoices)
        store.clear()
        XCTAssertNil(store.loadSnapshot())
    }
}
