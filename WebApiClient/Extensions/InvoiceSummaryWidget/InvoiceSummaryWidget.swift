import WidgetKit
import InvoiceSummaryWidgets

@available(iOSApplicationExtension 17.0, *)
@main
struct InvoiceSummaryWidgetBundle: WidgetBundle {
    var body: some Widget {
        InvoiceSummaryWidgetDefinition()
    }
}
