#import "WACWidgetBridge.h"
#import "WACFacture.h"
#import "WACClient.h"

@import WebApiClientShared;

static NSString * const kWidgetSuiteName = @"group.com.example.webapiclient";
static NSString * const kWidgetKindIdentifier = @"InvoiceSummaryWidget";

@implementation WACWidgetBridge

+ (void)storeFacturesSnapshot:(NSArray<WACFacture *> *)factures {
    if (factures.count == 0) {
        [self invalidateWidgetData];
        return;
    }

    NSMutableArray<NSDictionary *> *payload = [NSMutableArray arrayWithCapacity:factures.count];
    for (WACFacture *facture in factures) {
        if (![facture isKindOfClass:[WACFacture class]]) {
            continue;
        }
        NSString *number = facture.number ?: @"";
        NSString *clientName = facture.client.displayName ?: facture.client.name ?: facture.client.identifier ?: @"Client";
        NSDate *issueDate = facture.issueDate ?: [NSDate date];
        NSDecimalNumber *total = facture.totalHT ?: [NSDecimalNumber zero];

        NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
        dictionary[@"number"] = number;
        dictionary[@"client"] = clientName;
        dictionary[@"issueDate"] = issueDate;
        dictionary[@"total"] = total;
        [payload addObject:dictionary];
    }

    [WidgetSummaryBridge persistInvoices:payload.copy
                               suiteName:kWidgetSuiteName
                               widgetKind:kWidgetKindIdentifier
                               currencyCode:nil
                          localeIdentifier:[[NSLocale autoupdatingCurrentLocale] localeIdentifier]
                               generatedAt:[NSDate date]];
}

+ (void)invalidateWidgetData {
    [WidgetSummaryBridge clearSnapshotWithSuiteName:kWidgetSuiteName
                                         widgetKind:kWidgetKindIdentifier];
}

@end
