#import <Foundation/Foundation.h>

@class WACAuthService;

extern NSString * const WACAuthManagerDidLogoutNotification;

typedef void (^WACAuthManagerCompletion)(BOOL success, NSError *error);

@interface WACAuthManager : NSObject

- (instancetype)initWithAuthService:(WACAuthService *)service;

- (BOOL)hasValidToken;
- (void)loginWithUsername:(NSString *)username
                 password:(NSString *)password
                completion:(WACAuthManagerCompletion)completion;
- (void)logout;

@end
