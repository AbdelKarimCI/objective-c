#import <Foundation/Foundation.h>

@interface WACAuthConfiguration : NSObject

+ (NSString *)authority;
+ (NSString *)tokenPath;
+ (NSURL *)tokenURL;
+ (NSString *)clientId;
+ (NSString *)resource;

@end
