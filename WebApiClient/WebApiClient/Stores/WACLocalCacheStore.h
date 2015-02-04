#import <Foundation/Foundation.h>

@interface WACLocalCacheStore : NSObject

+ (NSArray *)loadJSONArrayForKey:(NSString *)key;
+ (NSDictionary *)loadJSONObjectForKey:(NSString *)key;
+ (void)saveJSONArray:(NSArray *)array forKey:(NSString *)key;
+ (void)saveJSONObject:(NSDictionary *)dictionary forKey:(NSString *)key;

@end
