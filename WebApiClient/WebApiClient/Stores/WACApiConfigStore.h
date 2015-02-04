#import <Foundation/Foundation.h>

@interface WACApiConfigStore : NSObject

+ (NSString *)defaultBaseURL;
+ (NSString *)currentBaseURL;
+ (BOOL)saveBaseURL:(NSString *)urlString;

@end
