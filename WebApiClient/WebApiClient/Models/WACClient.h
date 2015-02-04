#import <Foundation/Foundation.h>

@interface WACClient : NSObject <NSCopying, NSSecureCoding>

@property (nonatomic, copy, readonly) NSString *identifier;
@property (nonatomic, copy, readonly) NSString *name;
@property (nonatomic, copy, readonly) NSString *email;

- (instancetype)initWithIdentifier:(NSString *)identifier
                               name:(NSString *)name
                               email:(NSString *)email NS_DESIGNATED_INITIALIZER;

- (instancetype)initWithDictionary:(NSDictionary *)dictionary;
- (NSDictionary *)dictionaryRepresentation;
- (NSString *)displayName;

@end
