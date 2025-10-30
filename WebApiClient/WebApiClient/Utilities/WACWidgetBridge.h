#import <Foundation/Foundation.h>

@class WACFacture;

NS_ASSUME_NONNULL_BEGIN

@interface WACWidgetBridge : NSObject

+ (void)storeFacturesSnapshot:(NSArray<WACFacture *> *)factures;
+ (void)invalidateWidgetData;

@end

NS_ASSUME_NONNULL_END
