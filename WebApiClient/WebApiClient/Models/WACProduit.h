#import <Foundation/Foundation.h>

@interface WACProduit : NSObject <NSCopying, NSSecureCoding>

@property (nonatomic, copy, readonly) NSString *reference;
@property (nonatomic, copy, readonly) NSString *designation;
@property (nonatomic, strong, readonly) NSDecimalNumber *unitPrice;

- (instancetype)initWithReference:(NSString *)reference
                      designation:(NSString *)designation
                         unitPrice:(NSDecimalNumber *)unitPrice NS_DESIGNATED_INITIALIZER;

- (instancetype)initWithDictionary:(NSDictionary *)dictionary;
- (NSDictionary *)dictionaryRepresentation;

+ (NSDecimalNumber *)decimalFromValue:(id)value;

@end
