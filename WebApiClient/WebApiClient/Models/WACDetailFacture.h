#import <Foundation/Foundation.h>

@class WACProduit;

@interface WACDetailFacture : NSObject <NSCopying, NSSecureCoding>

@property (nonatomic, strong, readonly) WACProduit *product;
@property (nonatomic, assign, readonly) NSInteger quantity;
@property (nonatomic, strong, readonly) NSDecimalNumber *unitPrice;
@property (nonatomic, strong, readonly) NSDecimalNumber *lineTotal;

- (instancetype)initWithProduct:(WACProduit *)product
                       quantity:(NSInteger)quantity
                      unitPrice:(NSDecimalNumber *)unitPrice
                       lineTotal:(NSDecimalNumber *)lineTotal NS_DESIGNATED_INITIALIZER;

- (instancetype)initWithDictionary:(NSDictionary *)dictionary;
- (NSDictionary *)dictionaryRepresentation;

@end
