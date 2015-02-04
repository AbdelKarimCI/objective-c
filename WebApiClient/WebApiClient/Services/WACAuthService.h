#import <Foundation/Foundation.h>

typedef void (^WACAuthServiceCompletion)(NSString *accessToken, NSTimeInterval expiresIn, NSError *error);

@interface WACAuthService : NSObject

- (instancetype)initWithSession:(NSURLSession *)session;
- (void)passwordGrantWithUsername:(NSString *)username
                         password:(NSString *)password
                        completion:(WACAuthServiceCompletion)completion;

@end
