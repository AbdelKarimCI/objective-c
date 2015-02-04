#import <Foundation/Foundation.h>

@class WACClient;
@class WACDetailFacture;

@interface WACFacture : NSObject <NSCopying, NSSecureCoding>

@property (nonatomic, copy, readonly) NSString *number;
@property (nonatomic, strong, readonly) NSDate *issueDate;
@property (nonatomic, strong, readonly) WACClient *client;
@property (nonatomic, copy, readonly) NSArray<WACDetailFacture *> *details;
@property (nonatomic, strong, readonly) NSDecimalNumber *totalHT;

- (instancetype)initWithNumber:(NSString *)number
                      issueDate:(NSDate *)issueDate
                          client:(WACClient *)client
                         details:(NSArray<WACDetailFacture *> *)details
                         totalHT:(NSDecimalNumber *)totalHT NS_DESIGNATED_INITIALIZER;

- (instancetype)initWithDictionary:(NSDictionary *)dictionary;
- (NSDictionary *)dictionaryRepresentation;

@end
