#import <Foundation/Foundation.h>

@interface WACTokenStore : NSObject

+ (void)saveToken:(NSString *)token expiresIn:(NSTimeInterval)expiresIn;
+ (NSString *)currentToken;
+ (NSDate *)expirationDate;
+ (BOOL)hasValidToken;
+ (void)clear;

@end
